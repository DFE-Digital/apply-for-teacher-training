class CandidateInterface::ReferenceSendReminderComponent < ApplicationComponent
  attr_accessor :reference, :reference_actions_policy, :action_type
  delegate :can_send_reminder?, to: :reference_actions_policy
  delegate :reminder_sent_at, :requested_at, to: :reference

  def initialize(reference, action_type: :button)
    @reference = reference
    @action_type = action_type
    @reference_actions_policy = ReferenceActionsPolicy.new(@reference)
  end

  def remind_again_at
    (reminder_sent_at || requested_at) + TimeLimitConfig.minimum_hours_between_chaser_emails.hours
  end

  def next_automated_reminder_at
    reminder_dates = [
      requested_at + 7.days,
      requested_at + 14.days,
      requested_at + 28.days,
    ]
    reminder_dates.each do |reminder_date|
      return reminder_date if reminder_date > Time.zone.now
    end

    nil
  end
end
