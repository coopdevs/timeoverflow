RSpec.describe OffersController, type: :controller do
  render_views

  let(:organization) { Fabricate(:organization) }
  let(:member) { Fabricate(:member, organization: organization) }
  let(:offer) { Fabricate(:offer, user: member.user, organization: organization) }

  before { login(member.user) }

  it "links the category and tag labels to their selects in the post form" do
    get :new

    page = Nokogiri::HTML(response.body)
    %w[offer[category_id] offer[tag_list][]].each do |name|
      select = page.at_css("select[name='#{name}']")
      expect(page.at_css("label[for='#{select['id']}']")).to be_present, name
    end
  end

  it "keeps the contact details of a post in a description list" do
    member.user.update_columns(phone: "600100200")

    get :show, params: { id: offer.id }

    page = Nokogiri::HTML(response.body)
    expect(page.css("dt").size).to eq(2)
    expect(page.css("dt").map { |dt| dt.parent.name }.uniq).to eq(["dl"])
  end
end
