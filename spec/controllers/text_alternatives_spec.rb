RSpec.describe "Text alternatives for images and icons" do
  let(:organization) { Fabricate(:organization) }
  let(:manager) { Fabricate(:member, organization: organization, manager: true) }
  let(:member) { Fabricate(:member, organization: organization) }

  def page
    Nokogiri::HTML(response.body)
  end

  def images_without_alt
    page.css("img").reject { |img| img.key?("alt") }.map(&:to_html)
  end

  def links_without_name
    page.css("a").select do |link|
      link.text.strip.empty? && link["aria-label"].blank? &&
        link.css("img[alt]").none? { |img| img["alt"].present? }
    end.map(&:to_html)
  end

  describe UsersController, type: :controller do
    render_views

    before do
      member
      login(manager.user)
    end

    it "gives every image on the member list an alt attribute" do
      get :index

      expect(images_without_alt).to be_empty
      expect(page.css("span.glyphicon").map { |icon| icon["aria-hidden"] }.uniq).to eq(["true"])
    end

    it "names the link that deletes a transfer reason" do
      Persister::TransferPersister.new(
        Transfer.new(source: organization.account, destination: member.account, amount: 60, reason: "Thanks")
      ).save

      get :show, params: { id: member.user.id }

      expect(images_without_alt).to be_empty
      expect(links_without_name).to be_empty
      expect(page.css("a[aria-label='#{I18n.t('global.delete')}']")).not_to be_empty
    end
  end

  describe OffersController, type: :controller do
    render_views

    it "names the avatar link of the post author" do
      offer = Fabricate(:offer, organization: organization, user: member.user)
      login(manager.user)

      get :show, params: { id: offer.id }

      expect(images_without_alt).to be_empty
      expect(page.css("img[alt='#{member.display_name_with_uid}']")).not_to be_empty
    end
  end
end
