RSpec.describe 'users/signup' do
  let(:optional_field_ids) { %w[user_alt_phone user_gender user_date_of_birth user_postcode user_push_notifications] }

  before do
    assign :user, User.new
    allow(view).to receive(:admin?).and_return(false)
    allow(view).to receive(:current_organization).and_return(nil)
    allow(ENV).to receive(:fetch).and_call_original
  end

  it 'shows the optional profile fields by default' do
    render template: 'users/signup'

    expect(rendered).to include(*optional_field_ids)
  end

  it 'hides the optional profile fields listed in HIDDEN_USER_FIELDS' do
    allow(ENV).to receive(:fetch).with("HIDDEN_USER_FIELDS", "")
                                 .and_return("alt_phone,gender,date_of_birth,postcode,push_notifications")

    render template: 'users/signup'

    expect(rendered).to include('user_username', 'user_email', 'user_phone', 'user_description')
    expect(rendered).not_to include(*optional_field_ids)
  end
end
