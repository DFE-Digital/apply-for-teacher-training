module SupportInterface
  module ApplicationForms
    class SafeguardingIssuesController < SupportInterfaceController
      include AuthorizeSupportUserCandidateEditable

      before_action :set_application_form

      def show
        @application_form.update!(audit_comment: 'Accessing safeguarding information')
      end

      def interruption; end

    private

      def set_application_form
        @application_form = ApplicationForm.find(params.expect(:application_form_id))
      end
    end
  end
end
