module EndOfCycle
  class SendWinterRejectByDefaultReminderToProvidersWorker < ApplicationJob
    BATCH_SIZE = 120

    def perform
      return unless send_email?

      BatchDelivery.new(relation:, batch_size: BATCH_SIZE).each do |batch_time, providers|
        SendWinterRejectByDefaultReminderToProvidersBatchWorker.set(wait_until: batch_time).perform_later(providers.pluck(:id))
      end
    end

    def relation
      ids = ApplicationChoice.joins(:provider).where(current_recruitment_cycle_year: RecruitmentCycleTimetable.previous_year)
                             .where(rejected_by_default: false, declined_by_default: false)
                             .where('application_choices.status': EndOfCycle::RejectByDefaultService::REJECTABLE_STATUSES)
                             .pluck('providers.id').uniq
      Provider.where(id: ids)
    end

  private

    def send_email?
      EndOfCycle::ProviderEmailTimetabler.new.send_winter_reject_by_default_reminder_to_providers?
    end
  end

  class SendWinterRejectByDefaultReminderToProvidersBatchWorker < ApplicationJob
    def perform(provider_ids)
      Provider.where(id: provider_ids).includes(:provider_users).find_each do |provider|
        SendWinterRejectByDefaultReminderToProvidersService.new(provider).call
      end
    end
  end
end
