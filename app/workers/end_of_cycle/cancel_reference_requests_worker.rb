module EndOfCycle
  class CancelReferenceRequestsWorker < ApplicationJob
    BATCH_SIZE = 200

    def perform
      return unless run?

      BatchDelivery.new(relation:, stagger_over: 2.hours, batch_size: BATCH_SIZE).each do |batch_time, references|
        CancelReferenceRequestsSecondaryWorker.set(wait_until: batch_time).perform_later(references.pluck(:id).uniq)
      end
    end

  private

    def relation
      requested_references = ApplicationReference.joins(application_form: :application_choices).feedback_requested
      choice_ids = requested_references.pluck('application_choices.id')
      requested_reference_choice_ids = if run_cancel_reference_requests?
                                         january_form_ids = ApplicationChoice
                                           .course_starts_after_september(RecruitmentCycleTimetable.current_year)
                                           .where(id: choice_ids)
                                           .pluck(:application_form_id)

                                         ApplicationChoice
                                           .course_start_in_september(RecruitmentCycleTimetable.current_year)
                                           .where(id: choice_ids)
                                           .where.not(application_form_id: january_form_ids) # filter out sept application forms that also have a jan start
                                       elsif run_winter_cancel_reference_requests?
                                         previous_year_choices = ApplicationChoice.where(
                                           current_recruitment_cycle_year: RecruitmentCycleTimetable.previous_year,
                                           id: choice_ids,
                                         )
                                         previous_year_choices.rejected_by_default.where(
                                           'rejected_at >= ?', EndOfCycle::WinterJobTimetabler.new.winter_reject_by_default_at
                                         ).or(previous_year_choices.declined_by_default.where(
                                                'declined_at >= ?', EndOfCycle::WinterJobTimetabler.new.winter_decline_by_default_at
                                              ))
                                       end.ids
      requested_references.where(application_choices: { id: requested_reference_choice_ids })
    end

    def run?
      run_cancel_reference_requests? || run_winter_cancel_reference_requests?
    end

    def run_cancel_reference_requests?
      @run_cancel_reference_requests ||= EndOfCycle::JobTimetabler.new.run_cancel_reference_requests?
    end

    def run_winter_cancel_reference_requests?
      @run_winter_cancel_reference_requests ||= EndOfCycle::WinterJobTimetabler.new.run_winter_cancel_reference_requests?
    end
  end

  class CancelReferenceRequestsSecondaryWorker < ApplicationJob
    def perform(reference_ids)
      ApplicationReference.feedback_requested.where(id: reference_ids).find_each do |reference|
        CancelReferee.new.call(reference:)
      end
    end
  end
end
