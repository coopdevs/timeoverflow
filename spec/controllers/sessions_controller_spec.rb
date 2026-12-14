RSpec.describe SessionsController do
  let(:user) { Fabricate(:user, password: 'papapa22', password_confirmation: 'papapa22') }

  before do
    request.env["devise.mapping"] = Devise.mappings[:user]
  end

  describe '#new' do
    render_views

    it 'names the fields of the sign-in form and tells browsers what they hold' do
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

  describe '#create' do
    it 'does not show a notice flash message' do
      post :create, params: { user: { email: user.email, password: user.password } }

      expect(flash[:notice]).to be_nil
    end

    it 'redirects to the previous page' do
      session["user_return_to"] = offers_path

      post :create, params: { user: { email: user.email, password: user.password } }

      expect(response).to redirect_to(offers_path)
    end
  end

  describe '#destroy' do
    before do
      post :create, params: { user: { email: user.email, password: user.password } }
    end

    it 'does not show a notice flash message' do
      delete :destroy

      expect(flash[:notice]).to be_nil
    end
  end
end

RSpec.describe Devise::PasswordsController do
  render_views

  before do
    request.env["devise.mapping"] = Devise.mappings[:user]
  end

  describe '#new' do
    it 'names the e-mail field of the password reset form' do
      get :new

      email = Nokogiri::HTML(response.body).at_css("input[name='user[email]']")
      expect(email["aria-label"]).to be_present
      expect(email["autocomplete"]).to eq("email")
    end
  end

  describe '#edit' do
    it 'names the new password fields' do
      token = Fabricate(:user).send_reset_password_instructions

      get :edit, params: { reset_password_token: token }

      page = Nokogiri::HTML(response.body)
      fields = %w[password password_confirmation].map { |name| page.at_css("input[name='user[#{name}]']") }
      expect(fields.map { |field| field["aria-label"] }).to all(be_present)
      expect(fields.map { |field| field["autocomplete"] }).to eq(%w[new-password new-password])
    end
  end
end
