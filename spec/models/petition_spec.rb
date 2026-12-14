RSpec.describe Petition do
  it "starts as pending" do
    expect(Petition.new.status).to eq("pending")
  end

  it "keeps the stored values of the statuses" do
    expect(Petition.statuses).to eq("pending" => 0, "accepted" => 1, "declined" => 2)
  end
end
