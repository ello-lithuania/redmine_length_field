# frozen_string_literal: true

Redmine::Plugin.register :redmine_length_field do
  name 'Length custom field (mm and inches)'
  author 'dirbtuvems.lt'
  author_url 'https://dirbtuvems.lt/'
  description 'Adds a "Length" custom field format: type 1 1/2 in, 12 cm or 38.1 mm, store millimetres, show both units.'
  version '1.0.0'
  url 'https://github.com/ello-lithuania/redmine_length_field'
  requires_redmine version_or_higher: '5.1.0'
end

# Referencing the class loads it, which registers the field format.
RedmineLengthField::LengthFormat
