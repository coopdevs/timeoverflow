RSpec.describe SessionsController, type: :controller do
  render_views

  before { @request.env["devise.mapping"] = Devise.mappings[:user] }

  it "names the fields of the sign-in form and tells browsers what they hold" do
    get :new

    page = Nokogiri::HTML(response.body)
    email = page.at_css("input[name='user[email]']")
    password = page.at_css("input[name='user[password]']")
    expect(email["aria-label"]).to be_present
    expect(email["autocomplete"]).to eq("email")
    expect(password["aria-label"]).to be_present
    expect(password["autocomplete"]).to eq("current-password")
    expect(page.css("input[autofocus]").size).to eq(1)
  end
end

RSpec.describe Devise::PasswordsController, type: :controller do
  render_views

  before { @request.env["devise.mapping"] = Devise.mappings[:user] }

  it "names the e-mail field of the password reset form" do
    get :new

    email = Nokogiri::HTML(response.body).at_css("input[name='user[email]']")
    expect(email["aria-label"]).to be_present
    expect(email["autocomplete"]).to eq("email")
  end

  it "names the new password fields" do
    token = Fabricate(:user).send_reset_password_instructions

    get :edit, params: { reset_password_token: token }

    page = Nokogiri::HTML(response.body)
    fields = %w[password password_confirmation].map { |name| page.at_css("input[name='user[#{name}]']") }
    expect(fields.map { |field| field["aria-label"] }).to all(be_present)
    expect(fields.map { |field| field["autocomplete"] }).to eq(%w[new-password new-password])
  end
end
