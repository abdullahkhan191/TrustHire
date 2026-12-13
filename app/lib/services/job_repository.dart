import '../models/app_user.dart';
import '../models/job.dart';
import 'backend/remote_api.dart';
import 'demo_seed.dart';
import 'local_store.dart';
import 'media_store.dart';
import 'seed_loader.dart';

/// Reads and writes jobs against local storage.
///
/// On first run the seed JSON is copied into the store; from then on every
/// read and write goes to the local copy only.
///
/// **Local first, always.** A write lands here and is then handed to the
/// outbox — see [QueueWrite] — which offers it to the server afterwards.
/// Nothing in this class waits for a network, because the people this is for
/// lose signal in the middle of a job.
class JobRepository {
  JobRepository(
    this._store,
    this._mediaStore, [
    this._seedLoader = const SeedLoader(),
    this._queue,
  ]);

  final LocalStore _store;
  final MediaStore _mediaStore;
  final SeedLoader _seedLoader;

  /// Where a write goes once it is safely on the device. Null in tests that
  /// are about storage rather than about syncing, and in the seed pass —
  /// **the seed is not a change somebody made**, and queuing 183 jobs on first
  /// launch would hand a new user an outbox they never filled.
  final QueueWrite? _queue;

  /// Copies the seed data into local storage if this is a first run.
  ///
  /// Safe to call on every launch — it is a no-op once the seeded flag is set.
  Future<void> ensureSeeded() async {
    if (_store.readFlag(StoreKeys.seeded)) return;
    await resetToSeed();
  }

  /// Discards local changes and restores the bundled seed data.
  Future<void> resetToSeed() async {
    // Photos and recordings made on this device go too, or they would linger
    // in storage with no job referencing them.
    await _mediaStore.clear();

    final jobs = await _seedLoader.loadJobs();
    final users = await _seedLoader.loadUsers();

    await _store.writeCollection(
      StoreKeys.jobs,
      jobs.map((j) => j.toJson()).toList(growable: false),
    );
    await _store.writeCollection(
      StoreKeys.users,
      users.map((u) => u.toJson()).toList(growable: false),
    );

    // The rest of the demo's past — offers, ratings and each account's role,
    // trades and wallet. Written before the flag, so a failure part-way
    // through reseeds next launch rather than leaving jobs with no offers on
    // them and a hirer with nothing to choose between.
    await DemoSeed(_store, _seedLoader).install();

    await _store.writeFlag(StoreKeys.seeded, true);
  }

  /// All jobs, newest first.
  Future<List<Job>> fetchJobs() async {
    final raw = _store.readCollection(StoreKeys.jobs);
    if (raw == null) {
      // Store was cleared or corrupt — reseed rather than showing an empty map.
      await resetToSeed();
      final reseeded = _store.readCollection(StoreKeys.jobs) ?? const [];
      return _decodeJobs(reseeded);
    }
    return _decodeJobs(raw);
  }

  Future<List<AppUser>> fetchUsers() async {
    final raw = _store.readCollection(StoreKeys.users) ?? const [];
    return raw.map(AppUser.fromJson).toList(growable: false);
  }

  Future<void> saveJob(Job job) async {
    final jobs = await fetchJobs();
    final index = jobs.indexWhere((j) => j.id == job.id);

    if (index == -1) {
      jobs.add(job);
    } else {
      jobs[index] = job;
    }

    await _persist(jobs);
    await _queue?.call(
      PendingWrite(
        entity: RemoteEntity.job,
        id: job.id,
        data: job.toJson(),
        madeAt: DateTime.now(),
      ),
    );

    // Editing can drop a photo or replace a recording; the blob it used is
    // then unreferenced and would otherwise sit in storage forever.
    await _pruneMedia(jobs);
  }

  Future<void> deleteJob(String id) async {
    final jobs = await fetchJobs();
    jobs.removeWhere((j) => j.id == id);
    await _persist(jobs);
    await _pruneMedia(jobs);
  }

  /// Drops blobs no job references any more.
  Future<void> _pruneMedia(List<Job> jobs) async {
    final inUse = <String>{};
    for (final job in jobs) {
      inUse.addAll(job.photoPaths);
      if (job.voiceNotePath != null) inUse.add(job.voiceNotePath!);
      final proof = job.submissionPhotoPath;
      if (proof != null) inUse.add(proof);
    }
    await _mediaStore.pruneExcept(inUse);
  }

  Future<void> _persist(List<Job> jobs) async {
    await _store.writeCollection(
      StoreKeys.jobs,
      jobs.map((j) => j.toJson()).toList(growable: false),
    );
  }

  List<Job> _decodeJobs(List<Map<String, dynamic>> raw) {
    final jobs = raw.map(Job.fromJson).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return jobs;
  }
}
