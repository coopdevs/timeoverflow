RSpec.describe ManifestsController do
  describe "GET #show" do
    it "returns the web app manifest" do
      get :show

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/manifest+json")
      manifest = JSON.parse(response.body)
      expect(manifest).to include("name" => "TimeOverflow", "display" => "standalone", "start_url" => "/")
    end

    it "uses APP_NAME and THEME_COLOR" do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("APP_NAME", "TimeOverflow").and_return("Time Bank")
      allow(ENV).to receive(:fetch).with("THEME_COLOR", "#165e6d").and_return("#123456")

      get :show

      manifest = JSON.parse(response.body)
      expect(manifest).to include("name" => "Time Bank", "short_name" => "Time Bank", "theme_color" => "#123456")
    end

    it "lists only the icons present in public/" do
      get :show

      icons = JSON.parse(response.body)["icons"].map { |icon| icon["src"] }
      expected = ManifestHelper::MANIFEST_ICONS.map { |icon| icon[:src] }
                                              .select { |src| Rails.public_path.join(src.delete_prefix("/")).exist? }
      expect(icons).to eq(expected)
    end

    it "does not require accepting the terms" do
      user = Fabricate(:user, terms_accepted_at: nil)
      login(user)

      get :show

      expect(response).to have_http_status(:ok)
    end
  end
end
