# Amounts of time with the name of the time bank's unit.
#
# A time bank counts in hours unless its managers give the unit another name
# (Organization#time_unit). Without a custom name every amount looks exactly as
# before: "1:30", with no suffix.
module TimeUnitHelper
  # "1:30" or, with a custom unit, "1:30 Tal".
  def seconds_with_unit(seconds, organization = current_organization, default = mdash)
    amount = seconds_to_hm(seconds, default)
    return amount unless organization&.custom_time_unit? && seconds.present?

    "#{amount} #{organization.time_unit_abbr}"
  end

  # "2 hours", "1 talent", "5 talentów".
  def time_unit_quantity(count, organization = current_organization)
    "#{number_with_delimiter(count)} #{time_unit_name(count, organization)}"
  end

  def time_unit_name(count, organization = current_organization)
    organization ? organization.time_unit_name(count) : I18n.t("time_unit.name", count: count)
  end

  # Label of the field for whole units in the transfer form.
  def time_unit_field_label(organization = current_organization)
    return unless organization&.custom_time_unit?

    t("time_unit.field_label", unit: organization.time_unit_name(2).upcase_first,
                               abbreviation: organization.time_unit_abbr)
  end
end
