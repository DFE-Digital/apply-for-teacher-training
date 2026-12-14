require 'rails_helper'

RSpec.describe "Support user views a provider's sites" do
  include DfESignInHelpers

  scenario "Viewing a provider's sites" do
    given_i_am_a_support_user
    and_there_are_sites_for_a_provider
    when_i_visit_the_provider_sites_page
    then_i_see_all_of_the_provider_sites

    when_i_select_the_current_year_filter
    and_i_select_the_previous_year_filter
    and_i_click_on_apply_filters
    then_i_see_only_sites_for_the_selected_recruitment_cycles

    when_i_click_on_clear_filters
    then_i_see_all_of_the_provider_sites

    when_i_filter_by_name
    and_i_click_on_apply_filters
    then_i_see_only_sites_matching_the_name_filter

    when_i_click_on_clear_filters
    then_i_see_all_of_the_provider_sites

    when_i_filter_by_code
    and_i_click_on_apply_filters
    then_i_see_only_sites_matching_the_code_filter

    when_i_click_on_clear_filters
    then_i_see_all_of_the_provider_sites

    when_i_filter_by_postcode
    and_i_click_on_apply_filters
    then_i_see_only_sites_matching_the_postcode_filter
  end

  scenario "Viewing a provider's sites with no sites" do
    given_i_am_a_support_user
    and_there_are_no_sites_for_a_provider
    when_i_visit_the_provider_sites_page
    then_i_see_a_message_indicating_no_sites
  end

private

  def given_i_am_a_support_user
    sign_in_as_support_user
  end

  def and_there_are_sites_for_a_provider
    @provider = create(:provider)
    @site1 = create(:site, provider: @provider, name: 'Site 1', code: 'S1', postcode: 'AB1 2CD')
    @site2 = create(:site, provider: @provider, name: 'Site 2', code: 'S2', postcode: 'AB3 4EF')
    @site3 = create(:site, provider: @provider, name: 'Site 3', code: 'S3', postcode: 'AB5 6GH')
    @site_1_course_1 = build(:course, :full_time, provider: @provider, recruitment_cycle_year: RecruitmentCycleTimetable.current_year)
    @site_1_course_2 = build(:course, :full_time, provider: @provider, recruitment_cycle_year: RecruitmentCycleTimetable.previous_year)
    @site_2_course_1 = build(:course, :full_time, provider: @provider, recruitment_cycle_year: RecruitmentCycleTimetable.current_year)
    @site_3_course_1 = build(:course, :full_time, provider: @provider, recruitment_cycle_year: RecruitmentCycleTimetable.next_year)
    @site_1_course_option_1 = create(:course_option, course: @site_1_course_1, site: @site1)
    @site_1_course_option_2 = create(:course_option, course: @site_1_course_2, site: @site1)
    @site_2_course_option_1 = create(:course_option, course: @site_2_course_1, site: @site2)
    @site_3_course_option_1 = create(:course_option, course: @site_3_course_1, site: @site3)
    @random_site = create(:course_option).site
  end

  def and_there_are_no_sites_for_a_provider
    @provider = create(:provider)
  end

  def when_i_visit_the_provider_sites_page
    visit support_interface_provider_sites_path(@provider)
  end

  def then_i_see_all_of_the_provider_sites
    within("#site-#{@site1.id}-#{@site_1_course_1.recruitment_cycle_year}") do
      expect(page).to have_text(@site_1_course_1.recruitment_cycle_year)
      expect(page).to have_text(@site1.name_and_code)
      expect(page).to have_text(@site1.full_address)
    end
    within("#site-#{@site2.id}-#{@site_2_course_1.recruitment_cycle_year}") do
      expect(page).to have_text(@site_2_course_1.recruitment_cycle_year)
      expect(page).to have_text(@site2.name_and_code)
      expect(page).to have_text(@site2.full_address)
    end
    within("#site-#{@site3.id}-#{@site_3_course_1.recruitment_cycle_year}") do
      expect(page).to have_text(@site_3_course_1.recruitment_cycle_year)
      expect(page).to have_text(@site3.name_and_code)
      expect(page).to have_text(@site3.full_address)
    end
    within("#site-#{@site1.id}-#{@site_1_course_2.recruitment_cycle_year}") do
      expect(page).to have_text(@site_1_course_2.recruitment_cycle_year)
      expect(page).to have_text(@site1.name_and_code)
      expect(page).to have_text(@site1.full_address)
    end

    expect(page).to have_no_text(@random_site.name_and_code)
  end

  def when_i_select_the_current_year_filter
    check RecruitmentCycleTimetable.current_year.to_s
  end

  def and_i_select_the_previous_year_filter
    check RecruitmentCycleTimetable.previous_year.to_s
  end

  def and_i_click_on_apply_filters
    click_on 'Apply filters', match: :first
  end

  def then_i_see_only_sites_for_the_selected_recruitment_cycles
    within("#site-#{@site1.id}-#{@site_1_course_1.recruitment_cycle_year}") do
      expect(page).to have_text(@site_1_course_1.recruitment_cycle_year)
      expect(page).to have_text(@site1.name_and_code)
      expect(page).to have_text(@site1.full_address)
    end
    within("#site-#{@site2.id}-#{@site_2_course_1.recruitment_cycle_year}") do
      expect(page).to have_text(@site_2_course_1.recruitment_cycle_year)
      expect(page).to have_text(@site2.name_and_code)
      expect(page).to have_text(@site2.full_address)
    end
    within("#site-#{@site1.id}-#{@site_1_course_2.recruitment_cycle_year}") do
      expect(page).to have_text(@site_1_course_2.recruitment_cycle_year)
      expect(page).to have_text(@site1.name_and_code)
      expect(page).to have_text(@site1.full_address)
    end

    expect(page).to have_no_text(@random_site.name_and_code)
    expect(page).to have_no_text(@site3.name_and_code)
  end

  def when_i_click_on_clear_filters
    click_on 'Clear filters'
  end

  def when_i_filter_by_name
    fill_in 'Name', with: 'Site 1'
  end

  def then_i_see_only_sites_matching_the_name_filter
    within("#site-#{@site1.id}-#{@site_1_course_1.recruitment_cycle_year}") do
      expect(page).to have_text(@site_1_course_1.recruitment_cycle_year)
      expect(page).to have_text(@site1.name_and_code)
      expect(page).to have_text(@site1.full_address)
    end
    within("#site-#{@site1.id}-#{@site_1_course_2.recruitment_cycle_year}") do
      expect(page).to have_text(@site_1_course_2.recruitment_cycle_year)
      expect(page).to have_text(@site1.name_and_code)
      expect(page).to have_text(@site1.full_address)
    end

    expect(page).to have_no_text(@random_site.name_and_code)
    expect(page).to have_no_text(@site2.name_and_code)
    expect(page).to have_no_text(@site3.name_and_code)
  end

  def when_i_filter_by_code
    fill_in 'Code', with: 'S2'
  end

  def then_i_see_only_sites_matching_the_code_filter
    within("#site-#{@site2.id}-#{@site_2_course_1.recruitment_cycle_year}") do
      expect(page).to have_text(@site_2_course_1.recruitment_cycle_year)
      expect(page).to have_text(@site2.name_and_code)
      expect(page).to have_text(@site2.full_address)
    end

    expect(page).to have_no_text(@random_site.name_and_code)
    expect(page).to have_no_text(@site1.name_and_code)
    expect(page).to have_no_text(@site3.name_and_code)
  end

  def when_i_filter_by_postcode
    fill_in 'Postcode', with: 'AB5 6GH'
  end

  def then_i_see_only_sites_matching_the_postcode_filter
    within("#site-#{@site3.id}-#{@site_3_course_1.recruitment_cycle_year}") do
      expect(page).to have_text(@site_3_course_1.recruitment_cycle_year)
      expect(page).to have_text(@site3.name_and_code)
      expect(page).to have_text(@site3.full_address)
    end

    expect(page).to have_no_text(@random_site.name_and_code)
    expect(page).to have_no_text(@site2.name_and_code)
    expect(page).to have_no_text(@site1.name_and_code)
  end

  def then_i_see_a_message_indicating_no_sites
    expect(page).to have_text('No sites found for this provider.')
  end
end
