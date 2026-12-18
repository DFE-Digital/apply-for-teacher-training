require 'rails_helper'

RSpec.describe EndOfCycle::WinterRejectByDefaultWorker do
  let(:year) { RecruitmentCycleTimetable.current_year }
  let(:instance) { described_class.new }
  let(:last_september_course) { create(:course, recruitment_cycle_year: year - 1, start_date: Date.parse("01/09/#{year - 1}")) }
  let(:september_course) { create(:course, start_date: Date.parse("01/09/#{year}")) }
  let(:january_course) { create(:course, recruitment_cycle_year: year - 1, start_date: Date.parse("01/01/#{year}")) }
  let(:february_course) { create(:course, recruitment_cycle_year: year - 1, start_date: Date.parse("02/02/#{year}")) }
  let(:february_course_next_cycle) { create(:course, recruitment_cycle_year: year, start_date: Date.parse("02/02/#{year}")) }
  let(:duplicate_january_course) { create(:course, start_date: Date.parse("01/01/#{year}")) }
  let(:last_september_choice) do
    create(
      :application_choice,
      :inactive,
      current_recruitment_cycle_year: year - 1,
      course_option: create(:course_option, course: last_september_course),
    )
  end
  let(:inactive_jan_choice) do
    create(
      :application_choice,
      :inactive,
      current_recruitment_cycle_year: year - 1,
      course_option: create(:course_option, course: january_course),
    )
  end
  let(:duplicate_jan_choice_this_cycle) do
    create(
      :application_choice,
      :inactive,
      current_recruitment_cycle_year: year,
      course_option: create(:course_option, course: duplicate_january_course),
    )
  end
  let(:inactive_feb_start_choice) do
    create(
      :application_choice,
      :inactive,
      current_recruitment_cycle_year: year - 1,
      course_option: create(:course_option, course: february_course),
    )
  end
  let(:feb_start_choice_this_cycle) do
    create(
      :application_choice,
      :inactive,
      current_recruitment_cycle_year: year,
      course_option: create(:course_option, course: february_course_next_cycle),
    )
  end
  let(:interviewing_choice) do
    create(
      :application_choice,
      :interviewing,
      current_recruitment_cycle_year: year - 1,
      course_option: create(:course_option, course: january_course),
    )
  end
  let(:awaiting_decision_choice) do
    create(
      :application_choice,
      :awaiting_provider_decision,
      current_recruitment_cycle_year: year - 1,
      course_option: create(:course_option, course: january_course),
    )
  end
  let(:unsubmitted_choice) do
    create(
      :application_choice,
      current_recruitment_cycle_year: year - 1,
      course_option: create(:course_option, course: september_course),
    )
  end
  let(:unsubmitted_choice_this_cycle) do
    create(
      :application_choice,
      current_recruitment_cycle_year: year,
      course_option: create(:course_option, course: september_course),
    )
  end

  before do
    last_september_choice
    inactive_jan_choice
    duplicate_jan_choice_this_cycle
    inactive_feb_start_choice
    feb_start_choice_this_cycle
    interviewing_choice
    awaiting_decision_choice
    unsubmitted_choice
    unsubmitted_choice_this_cycle

    create(:application_choice, :offer, current_recruitment_cycle_year: year - 1)
    create(:application_choice, :offer, current_recruitment_cycle_year: year)
  end

  describe '#perform' do
    context 'where force is true' do
      it 'enqueues the secondary worker', time: mid_cycle do
        expect { instance.perform(force: true) }.to enqueue_job(EndOfCycle::WinterRejectByDefaultSecondaryWorker).with(
          contain_exactly(
            last_september_choice.application_form.id,
            inactive_jan_choice.application_form.id,
            inactive_feb_start_choice.application_form.id,
            interviewing_choice.application_form.id,
            awaiting_decision_choice.application_form.id,
          ),
        )
      end
    end

    context 'after winter reject by default dates' do
      it 'enqueues the secondary worker' do
        allow(instance).to receive_messages(run_winter_reject_by_default?: true)
        expect { instance.perform }.to enqueue_job(EndOfCycle::WinterRejectByDefaultSecondaryWorker).with(
          contain_exactly(
            last_september_choice.application_form.id,
            inactive_jan_choice.application_form.id,
            inactive_feb_start_choice.application_form.id,
            interviewing_choice.application_form.id,
            awaiting_decision_choice.application_form.id,
          ),
        )
      end
    end

    context 'before winter reject by default dates' do
      it 'enqueues the secondary worker' do
        allow(instance).to receive_messages(run_winter_reject_by_default?: false)
        expect { instance.perform }.not_to enqueue_job(EndOfCycle::WinterRejectByDefaultSecondaryWorker)
      end
    end
  end
end
