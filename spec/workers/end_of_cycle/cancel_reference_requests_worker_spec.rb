require 'rails_helper'

RSpec.describe EndOfCycle::CancelReferenceRequestsWorker do
  let(:year) { current_year }
  let(:september_course) { build(:course, start_date: Date.parse("01/09/#{year}")) }
  let(:january_course) { build(:course, :with_course_options, start_date: Date.parse("01/01/#{year + 1}")) }
  let(:september_application_choice) do
    create(
      :application_choice,
      current_recruitment_cycle_year: year,
      course_option: build(:course_option, course: september_course),
    )
  end
  let(:rejected_january_application_choice) do
    create(
      :application_choice,
      :rejected_by_default,
      current_recruitment_cycle_year: year - 1,
      course_option: build(:course_option, course: january_course),
    )
  end
  let(:declined_january_application_choice) do
    create(
      :application_choice,
      :declined_by_default,
      current_recruitment_cycle_year: year - 1,
      course_option: build(:course_option, course: january_course),
      )
  end
  let(:september_reference) { create(:reference, :feedback_requested, application_form: september_application_choice.application_form) }
  let(:rejected_january_reference) { create(:reference, :feedback_requested, application_form: rejected_january_application_choice.application_form) }
  let(:declined_january_reference) { create(:reference, :feedback_requested, application_form: declined_january_application_choice.application_form) }
  let(:not_requested_reference) { create(:reference, :not_requested_yet) }
  let(:feedback_refused_reference) { create(:reference, :feedback_refused) }
  let(:email_bounced_reference) { create(:reference, :email_bounced) }
  let(:cancelled_reference) { create(:reference, :cancelled) }
  let(:feedback_provided_reference) { create(:reference, :feedback_provided) }

  before do
    september_reference
    rejected_january_reference
    declined_january_reference
    not_requested_reference
    feedback_refused_reference
    email_bounced_reference
    cancelled_reference
    feedback_provided_reference
  end

  describe '#perform' do
    context 'after the decline by default date, and the course starts in September' do
      it 'enqueues secondary worker for references with requested feedback, with a September course', time: decline_by_default_run_date(current_year) do
        expect { described_class.new.perform }.to enqueue_job(EndOfCycle::CancelReferenceRequestsSecondaryWorker).with([september_reference.id])
      end
    end

    context 'after the decline by default date, and the application has courses ending in September and January', time: decline_by_default_run_date(current_year) do
      it 'does not enqueue a secondary worker for references with requested feedback, with a September course' do
        create(
          :application_choice,
          application_form: september_application_choice.application_form,
          current_recruitment_cycle_year: year,
          course_option: january_course.course_options.first,
        )
        expect { described_class.perform_now }.not_to enqueue_job(EndOfCycle::CancelReferenceRequestsSecondaryWorker)
      end
    end

    context 'after the winter decline by default date, and the course starting after September', time: after_winter_decline_by_default(current_year) do
      let(:instance) { described_class.new }

      it 'enqueues secondary worker for references with requested feedback, with a January course' do
        allow(instance).to receive(:run_winter_cancel_reference_requests?).and_return(true)
        expect { instance.perform }.to enqueue_job(EndOfCycle::CancelReferenceRequestsSecondaryWorker).with(
          [rejected_january_reference.id, declined_january_reference.id],
        )
      end
    end
  end
end
