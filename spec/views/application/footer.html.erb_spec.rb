RSpec.describe "application/_footer" do
  around do |example|
    keys = %w[HELP_URL PRIVACY_POLICY_URL]
    saved = keys.to_h { |k| [k, ENV[k]] }
    example.run
  ensure
    saved.each { |k, v| ENV[k] = v }
  end

  before do
    %w[HELP_URL PRIVACY_POLICY_URL].each { |k| ENV.delete(k) }
  end

  it "keeps the default help link and no privacy link" do
    render partial: "application/footer"

    expect(rendered).to include('href="https://adbdt.org/contacta/"')
    expect(rendered).not_to include(I18n.t("layouts.application.privacy_policy"))
  end

  it "uses the help link set in HELP_URL, in the same tab for a local path" do
    ENV["HELP_URL"] = "/help"
    render partial: "application/footer"

    expect(rendered).to include('<a href="/help">')
    expect(rendered).not_to include("adbdt.org")
  end

  it "shows a privacy policy link when PRIVACY_POLICY_URL is set" do
    ENV["PRIVACY_POLICY_URL"] = "https://example.org/privacy"
    render partial: "application/footer"

    expect(rendered).to include('href="https://example.org/privacy"')
    expect(rendered).to include(I18n.t("layouts.application.privacy_policy"))
  end

  it "links documents labelled help and privacy" do
    help = Document.create!(label: "help", title: "Help", content: "How to start")
    privacy = Document.create!(label: "privacy", title: "Privacy", content: "Your data")
    render partial: "application/footer"

    expect(rendered).to include(%(href="/documents/#{help.id}"))
    expect(rendered).to include(%(href="/documents/#{privacy.id}"))
  end
end
