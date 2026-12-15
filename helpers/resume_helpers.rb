# frozen_string_literal: true

module ResumeHelpers
  def all_jobs
    jobs = newest_first(data.resume.experience.coding) + newest_first(data.resume.experience.teaching)

    # put current jobs in front of past ones, with coding before teaching
    current, past = jobs.partition { |job| job.end_date.nil? }

    current + newest_first(past)
  end

  # Jobs as the compact resume tells them, without changing what the full resume says.
  def for_compact(jobs)
    jobs.map { |job| job.merge(job["compact_resume"] || {}) }.reject(&:skip)
  end

  def page_jobs
    current_page.data.compact_resume ? for_compact(all_jobs) : all_jobs
  end

  def newest_first(jobs)
    jobs.sort_by(&:start_date).reverse
  end

  def skill_years(jobs)
    results = Hash.new(0)
    jobs.each do |job|
      next unless job.skills? && job.skills.any?

      start = parse_date(job.start_date)
      end_date = job.end_date? ? parse_date(job.end_date) : Date.today
      years_experience = ((end_date - start) / 365).ceil
      job.skills.each do |skill|
        results[skill] = [years_experience, results[skill]].max
      end
    end

    results
  end

  def skills(jobs, num_years_range)
    # TODO: don't recompute every time
    results = skill_years(jobs).select { |_skill, yrs| num_years_range.include?(yrs) }.keys
    results.sort_by!(&:downcase)
    results
  end

  def hours_per_week(hours)
    "#{hours} #{"hour".pluralize(hours)}/week"
  end

  def num_employees(job)
    if job.respond_to? :employees
      num = number_with_delimiter(job.employees)
      "#{num} employees"
    end
  end

  def date_row(job, compact: false)
    [
      date_range(job, compact: compact),
      (hours_per_week(job.hours) unless compact),
      # num_employees(job)
    ].compact.join(", ")
  end
end
