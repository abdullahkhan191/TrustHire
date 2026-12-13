-- The worker submits the finished work and the hirer finishes the job
-- (FR-052 to FR-055, BR-15 to BR-17). `submitted` is the state in between.
alter type job_status add value if not exists 'submitted' before 'completed';

alter table jobs
  add column submission_note       text check (char_length(submission_note) <= 500),
  add column submission_photo_path text;
