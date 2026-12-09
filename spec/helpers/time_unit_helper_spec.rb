RSpec.describe TimeUnitHelper do
  let(:organization) { Fabricate(:organization) }

  before { helper.extend(ApplicationHelper) }
  after { I18n.locale = I18n.default_locale }

  it "shows amounts without a suffix when the time bank counts in hours" do
    expect(helper.seconds_with_unit(5400, organization)).to eq("1:30")
    expect(helper.time_unit_field_label(organization)).to be_nil
  end

  it "adds the short form of a custom unit" do
    organization.update!(time_unit_one: "talent", time_unit_other: "talents", time_unit_abbreviation: "Tal")

    expect(helper.seconds_with_unit(5400, organization)).to eq("1:30 Tal")
    expect(helper.seconds_with_unit(nil, organization)).to eq(helper.mdash)
  end

  it "names a quantity in the right plural form" do
    organization.update!(time_unit_one: "talent", time_unit_few: "talenty", time_unit_many: "talentów",
                         time_unit_other: "talentu", time_unit_abbreviation: "Tal")

    I18n.with_locale(:pl) do
      expect(helper.time_unit_quantity(1, organization)).to eq("1 talent")
      expect(helper.time_unit_quantity(3, organization)).to eq("3 talenty")
      expect(helper.time_unit_field_label(organization)).to eq("Talenty (1 Tal = 1 godzina)")
    end
  end
end
