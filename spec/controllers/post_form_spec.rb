RSpec.describe OffersController, "post form" do
  render_views

  let(:organization) { Fabricate(:organization) }
  let(:member) { Fabricate(:member, organization: organization) }

  before { login(member.user) }

  it "labels the optional group checkbox so that clicking the text checks it" do
    get :new

    expect(response.body).to include('for="offer_is_group"')
    expect(response.body).to include('id="offer_is_group"')
    expect(response.body).not_to include('for="post_is_group"')
    expect(response.body).not_to match(/<label[^>]*required[^>]*for="offer_is_group"/)
  end
end
