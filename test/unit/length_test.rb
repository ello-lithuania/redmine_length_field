# frozen_string_literal: true

require File.expand_path('../../../../test/test_helper', __dir__)

class LengthTest < ActiveSupport::TestCase
  fixtures :all

  Length = RedmineLengthField::Length

  def test_reads_common_spellings
    {
      '1 1/2 in' => 38.1, '1-1/2"' => 38.1, '1/2 inch' => 12.7, '2.5 in' => 63.5, '6 ft' => 1828.8,
      '12 cm' => 120.0, '1,25 m' => 1250.0, '38.1' => 38.1, '38,1 MM' => 38.1, '.5 in' => 12.7, '0' => 0.0
    }.each { |text, mm| assert_equal mm, Length.to_mm(text), text }
  end

  def test_rejects_other_text
    ['abc', '', '1/0 in', '12 kg', '-5 mm', '1 2 3', '1/2/3 in', "12 mm\nx"].each { |text| assert_nil Length.to_mm(text), text }
  end

  def test_inches
    { 38.1 => '1 1/2', 25.4 => '1', 12.7 => '1/2', 0 => '0', 0.397 => '1/64', 10 => '~25/64', 1000 => '~39 3/8',
      25.39 => '~1' }.each { |mm, text| assert_equal text, Length.inches(mm), mm.to_s }
  end

  def test_every_sixty_fourth_survives_a_round_trip
    (1..640).each do |i|
      text = "#{i}/64 in"
      assert_equal Rational(i, 64), Length.inches(Length.to_mm(text)).split.sum(&:to_r), text
    end
  end

  def test_custom_field
    field = IssueCustomField.new(:name => 'Bolt', :field_format => 'length_mm')
    assert_equal '38.1', field.format.set_custom_field_value(field, nil, '1 1/2 in')
    assert_equal '120', field.format.set_custom_field_value(field, nil, '12 cm')
    assert_empty field.format.validate_single_value(field, '38.1')
    assert_equal '38.1 mm (1 1/2 in)', field.format.formatted_value(nil, field, '38.1')
    assert_equal '', field.format.formatted_value(nil, field, '')
  end

  def test_issue_stores_millimetres_and_filter_finds_it
    field = IssueCustomField.generate!(:name => 'Bolt', :field_format => 'length_mm', :is_for_all => true,
                                       :is_filter => true, :trackers => Tracker.all)
    issue = Issue.generate!(:project_id => 1, :tracker_id => 1, :custom_field_values => { field.id => '1/2 in' })
    assert_equal '12.7', issue.reload.custom_field_value(field)

    issue.custom_field_values = { field.id => 'about a metre' }
    assert_not issue.valid?

    query = IssueQuery.new(:name => '_', :filters => {})
    query.add_filter("cf_#{field.id}", '><', ['12', '13'])
    assert_includes query.issues.map(&:id), issue.id
  end
end
