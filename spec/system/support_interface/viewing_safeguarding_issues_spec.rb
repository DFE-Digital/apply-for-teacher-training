require 'rails_helper'

RSpec.describe 'Viewing safeguarding issues' do
  include DfESignInHelpers

  scenario "Support user views a candidate's safeguarding declarations", :with_audited do
    given_i_am_a_support_user
    and_an_application_with_a_safeguarding_declaration_exists
    when_i_visit_the_application_form
    then_i_see_application_form_with_safeguarding_declaration

    when_i_click_on_view_safeguarding_declaration
    then_i_see_the_safeguarding_interruption_page

    when_i_click_on_cancel
    then_i_see_application_form_with_safeguarding_declaration

    when_i_click_on_view_safeguarding_declaration
    then_i_see_the_safeguarding_interruption_page

    when_i_click_on_view_safeguarding_declaration
    then_i_see_the_safeguarding_declaration_page
    and_the_access_to_view_safeguarding_is_logged

    when_i_visit_the_application_form
    and_i_click_the_history_tab
    then_i_see_the_access_to_view_safeguarding_is_logged_in_the_history
    and_i_see_i_can_view_the_safeguarding_declaration_from_the_history

    when_i_click_on_view_safeguarding_declaration
    then_i_see_the_safeguarding_interruption_page

    when_i_click_on_view_safeguarding_declaration
    then_i_see_the_safeguarding_declaration_page
    and_the_access_to_view_safeguarding_is_logged
  end

  scenario 'Support user views an application form with no safeguarding declaration' do
    given_i_am_a_support_user
    and_an_application_with_no_safeguarding_declaration_exists
    when_i_visit_the_application_form
    then_i_see_application_form_with_no_safeguarding_declaration
  end

  scenario 'Support user views recorded access to safeguarding declarations' do
    given_i_am_a_support_user
    and_an_application_with_a_safeguarding_declaration_exists
    and_a_support_user_has_accessed_an_applications_safeguarding_declaration
    when_i_visit_the_support_users_page
    and_i_click_on_view_confidential_data_requests_for_a_support_user
    then_i_see_the_confidential_data_requests_page

    when_i_click_on_users_accessing_safeguarding_information
    then_i_see_the_users_accessing_safeguarding_information_page
    and_i_see_the_audit_for_the_support_user_who_accessed_the_safeguarding_declaration
  end

private

  def given_i_am_a_support_user
    sign_in_as_support_user
    @support_user = SupportUser.find_by(email_address: 'user@apply-support.com')
  end

  def and_an_application_with_a_safeguarding_declaration_exists
    @application_form = create(
      :application_form,
      :with_safeguarding_issues_disclosed,
      first_name: 'John',
      last_name: 'Doe',
      created_at: 1.hour.ago,
    )
  end

  def when_i_visit_the_application_form
    visit support_interface_application_form_path(@application_form)
  end

  def then_i_see_application_form_with_safeguarding_declaration
    expect(page).to have_current_path(support_interface_application_form_path(@application_form))
    expect(page).to have_element(:h2, text: 'Safeguarding declaration')
    expect(page).to have_element(:p, text: 'The candidate has made a safeguarding declaration.')
    expect(page).to have_link(
      'View safeguarding declaration',
      href: support_interface_application_form_safeguarding_issues_interruption_path(@application_form),
    )
  end

  def when_i_click_on_view_safeguarding_declaration
    click_link 'View safeguarding declaration'
  end

  def then_i_see_the_safeguarding_interruption_page
    expect(page).to have_current_path(
        support_interface_application_form_safeguarding_issues_interruption_path(@application_form),
    )
    expect(page).to have_element(:h1, text: 'You must have a valid reason for viewing this safeguarding declaration')
    expect(page).to have_element(
      :p,
      text: 'This safeguarding declaration contains confidential information. You should only view it if you need to as part of your work.',
    )
    expect(page).to have_element(:p, text: 'Your access will be logged.')
  end

  def when_i_click_on_cancel
    click_on 'Cancel'
  end

  def then_i_see_the_safeguarding_declaration_page
    expect(page).to have_current_path(
      support_interface_application_form_safeguarding_issues_path(@application_form),
    )
    expect(page).to have_element(:h1, text: 'Safeguarding declaration')
    expect(page).to have_element(:dt, text: 'Do you want to share any safeguarding issues?')
    expect(page).to have_element(:dd, text: 'Yes')
    expect(page).to have_element(:dt, text: 'Relevant information')
    expect(page).to have_element(:dd, text: @application_form.safeguarding_issues)
  end

  def and_the_access_to_view_safeguarding_is_logged
    last_audit = @application_form.reload.audits.last
    expect(last_audit.action).to eq('update')
    expect(last_audit.auditable_id).to eq(@application_form.id)
    expect(last_audit.auditable_type).to eq('ApplicationForm')
    expect(last_audit.comment).to eq('Accessing safeguarding information')
    expect(last_audit.user_id).to eq(@support_user.id)
    expect(last_audit.user_type).to eq('SupportUser')
  end

  def and_i_click_the_history_tab
    click_link 'History'
  end

  def then_i_see_the_access_to_view_safeguarding_is_logged_in_the_history
    rows = page.all('table tr')
    access_row = rows.find { |row| row.has_text?("Comment on Application Form #{@support_user.email_address} (Support user)") }
    expect(access_row).to have_text('comment')
    expect(access_row).to have_text('Accessing safeguarding information')
  end

  def and_i_see_i_can_view_the_safeguarding_declaration_from_the_history
    rows = page.all('table tr')
    create_row = rows.find { |row| row.has_text?('Create Application Form') }
    expect(create_row).to have_no_text(@application_form.safeguarding_issues)
    expect(page).to have_link(
      'View safeguarding declaration',
      href: support_interface_application_form_safeguarding_issues_interruption_path(@application_form),
    )
  end

  def and_an_application_with_no_safeguarding_declaration_exists
    @application_form = create(
      :application_form,
      safeguarding_issues_status: :no_safeguarding_issues_to_declare,
      created_at: 1.hour.ago,
    )
  end

  def then_i_see_application_form_with_no_safeguarding_declaration
    expect(page).to have_current_path(support_interface_application_form_path(@application_form))
    expect(page).to have_element(:h2, text: 'Safeguarding declaration')
    expect(page).to have_element(
      :p,
      text: 'The candidate has declared no criminal convictions or other safeguarding issues.',
    )
    expect(page).to have_no_link(
      'View safeguarding declaration',
      href: support_interface_application_form_safeguarding_issues_interruption_path(@application_form),
    )
  end

  def and_a_support_user_has_accessed_an_applications_safeguarding_declaration
    @access_audit = Audited::Audit.create!(
      auditable: @application_form,
      action: 'update',
      audited_changes: {},
      comment: 'Accessing safeguarding information',
      user: @support_user,
    )
  end

  def when_i_visit_the_support_users_page
    visit support_interface_support_users_path
  end

  def and_i_click_on_view_confidential_data_requests_for_a_support_user
    click_on 'View confidential data requests by support users'
  end

  def then_i_see_the_confidential_data_requests_page
    expect(page).to have_current_path(confidential_data_requests_support_interface_support_users_path)
    expect(page).to have_element(:h1, text: 'Confidential data requests by support users')
    expect(page).to have_link('Users accessing safeguarding information', href: accessing_safeguarding_information_support_interface_support_users_path)
    expect(page).to have_link('Users exporting data', href: support_interface_data_exports_history_path)
  end

  def when_i_click_on_users_accessing_safeguarding_information
    click_on 'Users accessing safeguarding information'
  end

  def then_i_see_the_users_accessing_safeguarding_information_page
    expect(page).to have_current_path(accessing_safeguarding_information_support_interface_support_users_path)
    expect(page).to have_element(:h1, text: 'Users accessing safeguarding information')
    expect(page).to have_element(:th, text: 'Support user')
    expect(page).to have_element(:th, text: 'Candidate viewed')
    expect(page).to have_element(:th, text: 'Date')
  end

  def and_i_see_the_audit_for_the_support_user_who_accessed_the_safeguarding_declaration
    expect(page).to have_element(:td, text: @support_user.display_name)
    expect(page).to have_link(@application_form.full_name, href: support_interface_application_form_path(@application_form))
    expect(page).to have_element(:td, text: @access_audit.created_at.to_fs(:govuk_date_and_time))
  end
end
