module SupportInterface
  class SafeguardingReviewComponent < ApplicationComponent
    attr_reader :application_form

    def initialize(application_form:)
      @application_form = application_form
    end

    def share_safeguarding_issues
      application_form.has_safeguarding_issues_to_declare? ? 'Yes' : 'No'
    end

    def relevant_information
      application_form.safeguarding_issues || 'Not entered'
    end
  end
end
