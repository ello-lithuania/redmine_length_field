# frozen_string_literal: true

module RedmineLengthField
  # Reading and writing lengths in millimetres and inches.
  module Length
    # Exact by definition, so conversions are done with rational numbers.
    UNITS = {
      'mm' => Rational(1), 'cm' => Rational(10), 'm' => Rational(1000),
      'in' => Rational(254, 10), 'inch' => Rational(254, 10), 'inches' => Rational(254, 10), '"' => Rational(254, 10),
      'ft' => Rational(3048, 10), "'" => Rational(3048, 10)
    }.freeze

    NUMBER = %r{(?<whole>\d+)[ -](?<num>\d+)/(?<den>\d+)|(?<num>\d+)/(?<den>\d+)|(?<dec>\d+(?:[.,]\d+)?|[.,]\d+)}
    FORMAT = /\A(?:#{NUMBER})\s*(?<unit>mm|cm|m|inches|inch|in|ft|"|')?\z/i

    # The smallest fraction of an inch on a common tape measure or drill set.
    DENOMINATOR = 64

    # '1 1/2 in' => 38.1, '12 cm' => 120.0, '38,1' => 38.1, 'abc' => nil. No unit means millimetres.
    def self.to_mm(text)
      match = FORMAT.match(text.to_s.strip)
      return unless match

      number =
        if match[:dec]
          match[:dec].tr(',', '.').sub(/\A\./, '0.').to_r
        else
          den = match[:den].to_i
          return if den.zero?

          match[:whole].to_i + Rational(match[:num].to_i, den)
        end
      (number * UNITS.fetch((match[:unit] || 'mm').downcase)).round(3).to_f
    end

    # Stored form without a pointless '.0'.
    def self.store(millimetres)
      value = millimetres.to_f.round(3)
      value == value.to_i ? value.to_i.to_s : value.to_s
    end

    # Nearest 1/64 inch as '1 1/2', with '~' in front when the fraction is rounded.
    def self.inches(millimetres)
      exact = millimetres.to_f.round(3).to_r / UNITS['in']
      parts = (exact * DENOMINATOR).round
      # Values are stored to 0.001 mm, so a smaller difference is not a real one.
      sign = (Rational(parts, DENOMINATOR) - exact).abs * UNITS['in'] > Rational(1, 1000) ? '~' : ''
      whole, rest = parts.divmod(DENOMINATOR)
      fraction = Rational(rest, DENOMINATOR)
      text = [(whole unless whole.zero? && rest.positive?), (fraction unless rest.zero?)].compact.join(' ')
      "#{sign}#{text}"
    end

    # '38.1' => '38.1 mm (1 1/2 in)'
    def self.pretty(value)
      "#{store(value)} mm (#{inches(value)} in)"
    end
  end
end
