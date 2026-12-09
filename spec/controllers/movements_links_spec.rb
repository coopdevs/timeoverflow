RSpec.describe UsersController, "transfer history links" do
  render_views

  let(:organization) { Fabricate(:organization) }
  let(:member) { Fabricate(:member, organization: organization) }
  let(:other) { Fabricate(:member, organization: organization) }
  let(:inquiry) { Fabricate(:inquiry, user: other.user, organization: organization, title: "Need a ladder") }

  before do
    Fabricate(:transfer, source: member.account, destination: other.account, post: inquiry)
    login(member.user)
  end

  it "links an inquiry to the inquiry page" do
    get :show, params: { id: member.user.id }

    expect(response.body).to include(%(href="#{inquiry_path(inquiry)}"))
    expect(response.body).not_to include(%(href="#{offer_path(inquiry)}"))
  end
end
