RSpec.describe MembershipWarningJob, type: :job do
  let!(:org) { Fabricate(:organization) }
  let!(:user) { Fabricate(:user) }
  let!(:member) { Fabricate(:member, organization: org, user: user) }
  let!(:user_with_no_memberships) { Fabricate(:user) }
  let!(:user_with_no_memberships2) { Fabricate(:user, created_at: 15.days.ago) }

  describe '#perform' do
    it "should send emails in user's locale" do
      expect {
        MembershipWarningJob.perform_now
      }.to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it "does not remind a user who already applied to join a time bank" do
      Petition.create!(user: user_with_no_memberships2, organization: org)

      expect {
        MembershipWarningJob.perform_now
      }.not_to change { ActionMailer::Base.deliveries.count }
    end
  end
end
