col2luminance = function(col) {
  colSums(col2rgb(col) * c(0.2126, 0.7152, 0.0722) / 255)
}

contrast_color = function(col) {
  ifelse(col2luminance(col) < 0.5, "#ffffff", "#000000")
}

plot_palette = function(data) {
  data |>
    dplyr::mutate(text_color = contrast_color(color)) |>
    ggplot() +
    aes(n, y) +
    geom_tile(aes(fill = color)) +
    geom_text(aes(label = color, color = text_color), family = "mono") +
    scale_fill_identity() +
    scale_color_identity() +
    theme_void()
}

map_rbind = function(names, .f) {
  purrr::map(names, \(palette) {
    purrr::map(seq.int(2L, 8L), \(n) {
      tibble::tibble(palette, color = .f(palette, n), n) |>
        dplyr::mutate(y = seq_along(color))
    }) |>
      purrr::list_rbind()
  }) |>
    purrr::list_rbind()
}

# #######1#########2#########3#########4#########5#########6#########7#########

o = c("magma", "inferno", "plasma", "viridis", "cividis", "mako", "rocket", "turbo")

df_viridis = o |>
  map_rbind(\(x, n) scales::viridis_pal(option = x)(n) |> substr(1L, 7L)) |>
  dplyr::mutate(palette = factor(palette, levels = o)) |>
  print()

p = df_viridis |>
  plot_palette() +
  facet_wrap(vars(palette), ncol = 1L)
p
ggsave("palette-viridis.pdf", p, width = 6, height = 10)

# #######1#########2#########3#########4#########5#########6#########7#########

brewer_pal = RColorBrewer::brewer.pal.info |>
  tibble::rownames_to_column(var = "palette") |>
  tibble::as_tibble() |>
  dplyr::filter(category != "seq") |>
  print()

df_brewer = brewer_pal$palette |>
  map_rbind(\(x, n) scales::brewer_pal(palette = x)(n)) |>
  dplyr::mutate(palette = factor(palette, levels = brewer_pal$palette)) |>
  print()

p = df_brewer |>
  plot_palette() +
  facet_wrap(vars(palette), ncol = 2L, dir = "v")
p
ggsave("palette-brewer.pdf", p, width = 11, height = 14)

# #######1#########2#########3#########4#########5#########6#########7#########

df_std = palette.pals() |>
  map_rbind(\(x, n) unname(palette.colors(n, x))) |>
  dplyr::mutate(palette = factor(palette, levels = palette.pals())) |>
  print()

p = df_std |>
  plot_palette() +
  facet_wrap(vars(palette), ncol = 2L, dir = "v")
p
ggsave("palette-std.pdf", p, width = 11, height = 14)

# #######1#########2#########3#########4#########5#########6#########7#########

.tohoku_regular = c(
  murasaki = "#3E1485",
  kuro = "#000000",
  silver = "#766D6C"
) |>
  tibble::enframe() |>
  dplyr::mutate(class = "regular")

.tohoku_quasi = c(
  kimidori = "#9EBF13",
  fukamidori = "#006536",
  daidai = "#FF7000",
  cha = "#630B0C",
  akamurasaki = "#81017E",
  usuao = "#8DA9B2",
  nasukon = "#422161",
  gray = "#4D4D4D"
) |>
  tibble::enframe() |>
  dplyr::mutate(class = "quasi-regular")

tohoku_palette = dplyr::bind_rows(.tohoku_regular, .tohoku_quasi) |>
  dplyr::mutate(name = factor(name, levels = name)) |>
  print()

p = tohoku_palette |>
  dplyr::mutate(text_color = contrast_color(value)) |>
  ggplot() +
  aes(x = 0, y = 0, fill = value) +
  geom_raster() +
  geom_text(aes(label = stringr::str_c(name, "\n", value), color = text_color)) +
  scale_color_identity() +
  scale_fill_identity() +
  facet_wrap(vars(name), ncol = 3, labeller = label_none) +
  theme_void() +
  theme(legend.position = "none")
p
ggsave("palette-tohoku.pdf", p, width = 4, height = 3)
