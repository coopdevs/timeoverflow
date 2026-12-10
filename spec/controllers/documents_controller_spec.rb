RSpec.describe DocumentsController do
  render_views

  describe "GET #show" do
    let(:document) { Document.create!(label: "help", title: "How to start", content: "First steps") }

    it "shows a document as a page" do
      get :show, params: { id: document.id }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("How to start", "First steps")
    end

    it "shows a document in the modal" do
      get :show, params: { id: document.id, modal: true }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("modal-title", "How to start")
    end

    it "shows a placeholder for a missing document" do
      get :show, params: { id: 0, modal: true }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Missing document")
    end
  end
end
