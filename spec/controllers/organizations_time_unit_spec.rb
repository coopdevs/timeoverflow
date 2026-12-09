RSpec.describe OrganizationsController, type: :controller do
  let(:organization) { Fabricate(:organization) }
  let(:manager) { Fabricate(:member, organization: organization, manager: true) }

  it "lets a manager name the time unit" do
    login(manager.user)

    put :update, params: { id: organization.id, organization: {
      time_unit_one: "talent", time_unit_other: "talents", time_unit_abbreviation: "Tal"
    } }

    expect(organization.reload.time_unit_abbr).to eq("Tal")
  end

  it "shows the fields in the edit form" do
    login(manager.user)

    get :edit, params: { id: organization.id }

    expect(response.body).to include("organization[time_unit_abbreviation]")
  end
end
