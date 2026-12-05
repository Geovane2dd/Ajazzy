# Mouse picture

`mouse.png` (260 x 500) is an illustration made for this project, drawn with code
and covered by its GPL licence. It is used for every model. The mouse design and
the AJAZZ name belong to their owner.

If you replace it, update the button positions in `PHOTOS[]` in
`gui/page_buttons.c`. To add a picture for one model: add `<name>.png` here (only
one you have the right to redistribute), return `<name>` from
`ajazz_lookup_image()` in `devices/registry.c`, and add its positions to
`PHOTOS[]`.
