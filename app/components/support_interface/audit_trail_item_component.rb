module SupportInterface
  class AuditTrailItemComponent < ApplicationComponent
    include ViewHelper

    def initialize(audit:)
      @audit = audit
    end

    def audit_entry_event_label
      if audit.comment.present? && audit.audited_changes.empty?
        "Comment on #{audit.auditable_type.titlecase}"
      elsif audit.auditable_type == 'ProviderPermissions'
        label_for_provider_permission_change(audit)
      elsif audit.auditable_type == 'ProviderRelationshipPermissions'
        label_for_provider_relationship_permission_change(audit)
      else
        "#{audit.action.capitalize} #{audit.auditable_type.titlecase} ##{audit.auditable_id}"
      end
    end

    def audit_entry_user_label
      if audit.user_type == 'Candidate'
        "#{audit.user.email_address} (Candidate)"
      elsif audit.user_type == 'ApplicationReference'
        if audit.user
          "#{audit.user.name} - #{audit.user.email_address} (Referee)"
        else
          'Deleted referee'
        end
      elsif audit.user_type == 'VendorApiUser'
        "#{audit.user.email_address} (Vendor API)"
      elsif audit.user_type == 'SupportUser'
        "#{audit.user.email_address} (Support user)"
      elsif audit.user_type == 'ProviderUser'
        "#{audit.user.email_address} (Provider user)"
      elsif audit.username.present?
        audit.username
      else
        '(Unknown User)'
      end
    end

    def changes
      interesting_changes = audit.audited_changes.merge(comment_change).compact_blank

      interesting_changes.map do |attribute, values|
        AuditTrailChange.new(attribute:, values:, audit:)
      end
    end

    def comment_change
      { 'comment' => audit.comment }
    end

    attr_reader :audit

  private

    def label_for_provider_permission_change(audit)
      case audit.action
      when 'create'
        provider = Provider.find(audit.audited_changes['provider_id'])
        "Access granted for #{provider.name}"
      when 'update'
        # permissions record may not exist, user no longer associated with provider
        provider = ProviderPermissions.find_by(id: audit.auditable_id)&.provider
        provider_name = if provider
                          provider.name
                        else
                          creation_record = Audited::Audit.find_by(
                            auditable_type: 'ProviderPermissions',
                            auditable_id: audit.auditable_id,
                            action: 'create',
                          )

                          if creation_record
                            Provider.find_by(id: creation_record.audited_changes['provider_id']).name
                          else
                            'a provider'
                          end
                        end
        "Permissions changed for #{provider_name}"
      when 'destroy'
        provider = Provider.find(audit.audited_changes['provider_id'])
        "Access revoked for #{provider.name}"
      end
    end

    def label_for_provider_relationship_permission_change(audit)
      training_provider = audit.auditable.training_provider
      ratifying_provider = audit.auditable.ratifying_provider

      case audit.action
      when 'create'
        "Permission relationship between training provider #{training_provider.name} and ratifying provider #{ratifying_provider.name} created"
      when 'update'
        "Permission relationship between training provider #{training_provider.name} and ratifying provider #{ratifying_provider.name} changed"
      end
    end

    class AuditTrailChange
      include Rails.application.routes.url_helpers
      include GovukVisuallyHiddenHelper
      include GovukLinkHelper
      include GovukComponentsHelper
      include GovukListHelper

      REDACTED_ATTRIBUTES = %w[
        sex disabilities ethnic_group ethnic_background
        hesa_sex hesa_disabilities hesa_ethnicity
      ].freeze

      attr_reader :values, :attribute, :audit

      def initialize(attribute:, values:, audit: nil)
        @attribute = attribute
        @values = values
        @audit = audit
      end

      def formatted_values
        return '[REDACTED]' if REDACTED_ATTRIBUTES.include?(@attribute)
        return safeguarding_issues_values if @attribute == 'safeguarding_issues'
        return values.map { |v| redact_equality_and_diversity_data(v) || 'nil' }.join(' → ') if values.is_a?(Array)

        (redact_equality_and_diversity_data(values) || 'nil').to_s
      end

    private

      def redact_equality_and_diversity_data(value)
        return value unless value.is_a? Hash

        REDACTED_ATTRIBUTES.each do |field|
          next unless value[field]

          value[field] = '[REDACTED]'
        end

        value
      end

      def safeguarding_issues_values
        link_href = if audit&.auditable_type == 'ApplicationForm' && audit&.auditable_id.present?
                      support_interface_application_form_safeguarding_issues_interruption_path(application_form_id: audit.auditable_id)
                    end
        if link_href.present? && values.is_a?(String)
          {
            type: 'link',
            link_text: 'View safeguarding declaration',
            link_href:,
          }
        elsif link_href.present?
          {
            type: 'link',
            original: values.first.present? ? '[REDACTED]' : 'nil',
            link_text: 'View safeguarding declaration',
            link_href:,
            join: ' → ',
          }
        else
          '[REDACTED]'
        end
      end
    end
  end
end
