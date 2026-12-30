# frozen_string_literal: true

module RedmineLengthField
  # Stored as a plain number of millimetres, so filters, sorting and totals work as for a float field.
  class LengthFormat < Redmine::FieldFormat::FloatFormat
    add 'length_mm'
    self.form_partial = nil
    self.totalable_supported = true

    def label
      'label_length_mm'
    end

    # Text that cannot be read is kept as typed, so that the form can show it next to the error.
    def set_custom_field_value(custom_field, custom_field_value, value)
      value = super
      value.is_a?(Array) ? value.map { |v| normalize(v) } : normalize(value)
    end

    def validate_single_value(custom_field, value, customized=nil)
      Length.to_mm(value) ? [] : [::I18n.t(:error_length_mm)]
    end

    def formatted_value(view, custom_field, value, customized=nil, html=false)
      Array.wrap(value).reject(&:blank?).map { |v| Length.to_mm(v) ? Length.pretty(v) : v.to_s }.join(', ')
    end

    private

    def normalize(value)
      millimetres = Length.to_mm(value)
      millimetres ? Length.store(millimetres) : value
    end
  end
end
