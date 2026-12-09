RSpec.describe Organization do
  describe "time unit" do
    let(:organization) { Fabricate(:organization) }
    let(:talents) do
      { time_unit_one: "talent", time_unit_few: "talenty", time_unit_many: "talentów",
        time_unit_other: "talentu", time_unit_abbreviation: "Tal" }
    end

    after { I18n.locale = I18n.default_locale }

    it "counts in hours by default" do
      expect(organization.custom_time_unit?).to be(false)
      expect(organization.time_unit_name(1, locale: :en)).to eq("hour")
      expect(organization.time_unit_name(3, locale: :en)).to eq("hours")
      expect(organization.time_unit_name(5, locale: :pl)).to eq("godzin")
    end

    it "uses the plural forms of the language for a custom unit" do
      organization.update!(talents)

      names = [1, 2, 5, 22, 12, 1.5].map { |count| organization.time_unit_name(count, locale: :pl) }

      expect(names).to eq(%w[talent talenty talentów talenty talentów talentu])
      expect(organization.time_unit_abbr).to eq("Tal")
    end

    it "falls back to the other form when a form is missing" do
      organization.update!(time_unit_one: "talent", time_unit_other: "talents", time_unit_abbreviation: "Tal")

      expect(organization.time_unit_name(3, locale: :pl)).to eq("talents")
    end

    it "strips the names and needs a name for 1 and a short form" do
      organization.time_unit_few = " talenty "

      expect(organization).not_to be_valid
      expect(organization.errors.attribute_names).to include(:time_unit_one, :time_unit_abbreviation)
      expect(organization.time_unit).to eq("few" => "talenty")
    end

    it "goes back to hours when all names are cleared" do
      organization.update!(talents)
      organization.update!(talents.transform_values { "" })

      expect(organization.reload.custom_time_unit?).to be(false)
    end
  end
end
