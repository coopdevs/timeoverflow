RSpec.describe "Translated interface texts", type: :controller do
  let(:organization) { Fabricate(:organization) }
  let(:member) { Fabricate(:member, organization: organization) }
  let(:offer) { Fabricate(:offer, user: member.user, organization: organization) }

  describe OffersController do
    render_views

    before { login(member.user) }

    it "sets the page language and translates the delete confirmation" do
      get :show, params: { id: offer.id }

      expect(response.body).to include('<html lang="es">')
      expect(response.body).to include(%(data-confirm="#{I18n.t('global.sure_delete_post')}"))
      expect(response.body).not_to include("sure?")
    end
  end

  describe PetitionsController do
    it "translates the not authorized message" do
      petition = Petition.create!(user: Fabricate(:user), organization: organization)
      login(member.user)

      put :update, params: { id: petition.id, status: "accepted" }

      expect(flash[:error]).to eq("No tienes permiso para realizar esta acción.")
    end
  end
end
