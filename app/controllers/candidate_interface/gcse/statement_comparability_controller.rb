module CandidateInterface
  class Gcse::StatementComparabilityController < Gcse::InternationalBaseController
    skip_before_action :verify_edit_authorized_section, if: -> { current_qualification.enic_reference.blank? && action_name.in?(%w[edit update]) }

    def new
      @enic_form = GcseEnicForm.build_from_qualification(current_qualification)
      @form_path = x_gcse_new_statement_comparability_path(@subject)
    end

    def edit
      @enic_form = GcseEnicForm.build_from_qualification(current_qualification)
      @return_to = return_to_after_edit(default: candidate_interface_gcse_review_path(@subject))
      @form_path = x_gcse_edit_statement_comparability_path(@subject)
    end

    def create
      @enic_form = GcseEnicForm.new(enic_params)
      @form_path = x_gcse_new_statement_comparability_path(@subject)

      if @enic_form.save(current_qualification)
        redirect_to candidate_interface_gcse_details_new_year_path(@subject)
      else
        track_validation_error(@enic_form)
        render :new
      end
    end

    def update
      @enic_form = GcseEnicForm.new(enic_params)
      @return_to = return_to_after_edit(default: candidate_interface_gcse_review_path(@subject))
      @form_path = x_gcse_edit_statement_comparability_path(@subject)

      if @enic_form.save(current_qualification)
        redirect_to @return_to[:back_path]
      else
        track_validation_error(@enic_form)
        render :edit
      end
    end

  private

    def enic_params
      strip_whitespace params
                         .expect(candidate_interface_gcse_enic_form: %i[enic_reference comparable_uk_qualification])
    end
  end
end
