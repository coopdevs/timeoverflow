RSpec.describe UsersController, type: :controller do
  render_views

  let(:organization) { Fabricate(:organization) }
  let(:admin) { Fabricate(:member, organization: organization, manager: true) }
  let(:png) { Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==") }

  def add_members_with_pictures(count)
    count.times do
      member = Fabricate(:member, organization: organization)
      member.user.avatar.attach(io: StringIO.new(png), filename: "a.png", content_type: "image/png")
    end
  end

  def picture_queries(action)
    queries = []
    callback = ->(*, payload) { queries << payload[:sql] if payload[:sql] =~ /active_storage_(attachments|blobs)/ && !payload[:cached] }
    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { get action }
    expect(response).to have_http_status(:ok)
    queries.size
  end

  before { login(admin.user) }

  [:index, :manage].each do |action|
    it "loads the pictures of the members on #{action} with the same number of queries for few and many members" do
      add_members_with_pictures(2)
      few = picture_queries(action)
      add_members_with_pictures(6)

      # Without preloading, every member on the page costs one more query.
      expect(picture_queries(action)).to be <= few
    end
  end
end
