# Length custom field for Redmine (mm and inches)

Adds **Length (mm and inches)** to the list of custom field formats, for teams whose drawings, parts and suppliers do not all use the same units.

| You type | Stored | Shown |
|---|---|---|
| `1 1/2 in` or `1-1/2"` | `38.1` | 38.1 mm (1 1/2 in) |
| `12 cm` | `120` | 120 mm (~4 23/32 in) |
| `10` | `10` | 10 mm (~25/64 in) |

- reads mm, cm, m, in, inch, `"`, ft and `'`; a number without a unit is millimetres; comma or point
- stores plain millimetres, so filters ("between 12 and 13"), sorting and totals work as for a float field
- shows inches as the nearest 1/64, with `~` when the fraction is rounded
- text that is not a length gives a validation error
- filters and totals use millimetres; feet and inches together (`5' 6"`) are not read
- English and Lithuanian, no migrations, no extra gems

Tests run on Redmine 5.1, 6.0 and 6.1.

## Install

```sh
cd /path/to/redmine/plugins
git clone https://github.com/ello-lithuania/redmine_length_field.git
```

Restart Redmine, then go to *Administration → Custom fields → New custom field* and choose **Length (mm and inches)**.

## Uninstall

Delete the custom fields that use this format, remove `plugins/redmine_length_field` and restart.

## Author

Made for the Lithuanian tool shop [dirbtuvems.lt](https://dirbtuvems.lt/), written with the help of AI (Claude).

## License

MIT
