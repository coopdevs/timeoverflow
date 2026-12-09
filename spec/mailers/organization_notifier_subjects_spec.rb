RSpec.describe OrganizationNotifier do
  let(:organization) { Fabricate(:organization, name: "Garden") }
  let(:manager) { Fabricate(:user, locale: :es) }
  let(:user) { Fabricate(:user, locale: :es) }
  let(:petition) { Petition.create!(user: user, organization: organization) }

  before { Fabricate(:member, organization: organization, user: manager, manager: true) }

  it "translates the subject of the new application e-mail" do
    expect(described_class.new_petition(petition).subject).to eq("Nueva solicitud - Garden")
  end

  it "translates the subject of the application sent e-mail" do
    expect(described_class.petition_sent(petition).subject).to eq("Solicitud enviada correctamente")
  end

  it "translates the subject of the membership deleted e-mail" do
    expect(described_class.member_deleted("Ana", organization).subject).to eq("Membresía eliminada - Garden")
  end

  it "translates the subject of the reminder to join a time bank" do
    expect(described_class.no_membership_warning(user).subject).to eq("No olvides unirte a un banco de tiempo")
  end

  it "keeps the English subjects" do
    user.update!(locale: :en)

    expect(described_class.no_membership_warning(user).subject).to eq("Do not forget to join a Timebank")
    expect(described_class.petition_sent(petition).subject).to eq("Application sent correctly")
  end
end
