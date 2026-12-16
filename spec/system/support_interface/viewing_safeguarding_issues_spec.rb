require 'rails_helper'

RSpec.describe 'Viewing safeguarding issues' do
  include DfESignInHelpers

  scenario "Support user views a candidate's safeguarding declarations" do
    given_i_am_a_support_user
  end

  private

  def given_i_am_a_support_user
    sign_in_as_support_user
  end
end
