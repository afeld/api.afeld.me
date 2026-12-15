require "active_support"
require "active_support/core_ext/object/blank"
require "active_support/core_ext/string/inflections"
require "hashie"
require "json"
require_relative "../helpers/resume_helpers"
require_relative "../helpers/time_helpers"

class TestableResumeHelpers
  include TimeHelpers
  include ResumeHelpers

  def data
    resume = JSON.load_file("data/resume.json")
    Hashie::Mash.new({resume: resume})
  end
end

RSpec.describe ResumeHelpers do
  before { @helper = TestableResumeHelpers.new }

  describe "#all_jobs" do
    it "lists current coding jobs, then current teaching jobs, then past ones, newest first" do
      job = ->(name, start_date, end_date = nil) { {name: name, start_date: start_date, end_date: end_date} }
      experience = {
        coding: [job.call("old past", "2010-01", "2011-01"), job.call("current coding", "2012-01")],
        teaching: [job.call("new past", "2020-01", "2021-01"), job.call("current teaching", "2022-01")]
      }
      allow(@helper).to receive(:data).and_return(Hashie::Mash.new({resume: {experience: experience}}))

      expect(@helper.all_jobs.map(&:name)).to eq(["current coding", "current teaching", "new past", "old past"])
    end
  end

  describe "#for_compact" do
    it "applies each job's compact_resume overrides, and leaves out skipped jobs" do
      jobs = [
        Hashie::Mash.new({title: "Lecturer", url: "x", compact_resume: {title: "Professor", url: nil}}),
        Hashie::Mash.new({title: "Founder", compact_resume: {skip: true}}),
        Hashie::Mash.new({title: "Engineer"})
      ]

      result = @helper.for_compact(jobs)

      expect(result.map(&:title)).to eq(["Professor", "Engineer"])
      expect(result.first.url).to be_nil
      expect(jobs.first.title).to eq("Lecturer")
    end
  end

  describe "#date_row" do
    let(:job) { Hashie::Mash.new({start_date: "2019-01", end_date: "2020-01", hours: 20}) }

    it "includes the hours per week" do
      expect(@helper.date_row(job)).to end_with(", 20 hours/week")
    end

    it "leaves out the hours per week when compact" do
      expect(@helper.date_row(job, compact: true)).to eq(@helper.date_range(job))
    end
  end

  describe "#skill_years" do
    it "sums the years for skills" do
      jobs = [
        Hashie::Mash.new({
          start_date: "2019-01-01",
          end_date: "2020-01-01",
          skills: ["foo", "bar"]
        }),
        Hashie::Mash.new({
          start_date: "2020-01-01",
          end_date: "2021-01-01",
          skills: ["foo"]
        })
      ]

      expect(@helper.skill_years(jobs)).to eq({
        "foo" => 2,
        "bar" => 1
      })
    end

    it "rounds up" do
      jobs = [
        Hashie::Mash.new({
          start_date: "2019-01-01",
          end_date: "2019-06-01",
          skills: ["foo"]
        })
      ]

      expect(@helper.skill_years(jobs)).to eq({"foo" => 1})
    end
  end

  describe "#skills" do
    it "returns all skills for full range" do
      jobs = @helper.all_jobs
      skills = @helper.skills(jobs, 0..100)
      all_skills = jobs.map(&:skills).flatten.uniq.compact

      expect(skills).to match_array(all_skills)
    end

    it "includes jobs in range" do
      skills = ["foo", "bar"]
      jobs = [
        Hashie::Mash.new({
          start_date: "2019-01-01",
          end_date: "2020-01-01",
          skills: skills
        })
      ]

      expect(@helper.skills(jobs, 0..1)).to match_array(skills)
    end

    it "excludes jobs out of range" do
      jobs = [
        Hashie::Mash.new({
          start_date: "2019-01-01",
          end_date: "2020-01-01",
          skills: ["foo", "bar"]
        })
      ]

      expect(@helper.skills(jobs, 2..3)).to eq([])
    end
  end
end
