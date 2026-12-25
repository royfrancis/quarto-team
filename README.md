# quarto-team [![deploy](https://github.com/royfrancis/quarto-team/actions/workflows/main.yml/badge.svg)](https://github.com/royfrancis/quarto-team/actions/workflows/main.yml)

A Quarto extension to add team profile grids to HTML and RevealJS documents

![](preview.webp)

## Features

- Responsive grid of team members with photo, name and description
- Links on photos and names, and icons for email, website, GitHub, LinkedIn and ORCID
- Adjustable photo size and border radius, for a whole team or a single member
- Adjustable spacing, alignment and number of columns
- Members defined in YAML metadata or inline in the shortcode
- Markdown and HTML in names and descriptions
- Custom CSS classes for names, photos and descriptions

## Install

- Requires Quarto >= 1.4.0
- In the root of the Quarto project, run in the terminal:

```bash
quarto add royfrancis/quarto-team
```

This installs the extension in the `_extensions` folder.

## Usage

### YAML metadata

Define teams in the YAML frontmatter and reference by label:

```yaml
---
team:
  - team-1:
    - name: Zaria West
      name_url: https://quarto.org/
      image: image.jpg
      image_url: https://quarto.org/
      description: Description
---

{{< team team-1 >}}
```

### Inline arguments

A single member can be written directly in the shortcode:

```
{{< team name="Koa Amin" image="image.jpg" description="President" >}}
```

Several members are passed as JSON:

```
{{< team items='[{"name":"Koa Amin","image":"koa.jpg","description":"President"},{"name":"Albert Parker","image":"albert.jpg"}]' >}}
```

### Image size and border radius

Set `image_size` and `image_radius` in the shortcode for all images in a team, or on a member for that image only. A member's own value is used before the team's value.

```yaml
---
team:
  - team-1:
    - name: Zaria West
      image: image.jpg
      image_size: 220px
    - name: Koa Amin
      image: koa.jpg
---

{{< team team-1 image_size="120px" image_radius="10px" >}}
```

### Spacing, alignment and columns

These shortcode arguments change the layout of the whole team:

```
{{< team team-1 gap="40px" align="center" columns=3 >}}
```

### Profile links

Set `links` on a member to show icons below the description:

```yaml
---
team:
  - team-1:
    - name: Koa Amin
      image: koa.jpg
      links:
        email: koa@example.com
        website: https://example.com
        github: octocat
        linkedin: koa-amin
        orcid: 0000-0002-1825-0097
---

{{< team team-1 >}}
```

For more examples, see the [documentation](https://royfrancis.github.io/quarto-team/usage.html) and the [playground](https://royfrancis.github.io/quarto-team/playground.html).

## Options

### Member options

Set for each member in the YAML or in the `items` JSON.

| Option | Default | Description |
|---|---|---|
| `name` | *(required)* | Name of the member. Markdown and HTML are supported |
| `image` | *(required)* | Path or URL of the image |
| `description` | none | Text below the name. Markdown and HTML are supported |
| `name_url` | none | Link on the name |
| `image_url` | none | Link on the image |
| `links` | none | Profile links shown as icons, see [Links](#links) |
| `image_size` | team value | Width and height of the image, such as `120px` or `8em`. A number without a unit is in pixels |
| `image_radius` | team value | Border radius of the image, such as `10px` or `50%`. A number without a unit is in pixels |
| `id` | automatic | Last part of the HTML ID of the member |

### Shortcode arguments

| Argument | Default | Description |
|---|---|---|
| `label` | automatic for inline teams | Label of the team. It can also be the first argument, without a name |
| `items` | none | JSON array of members |
| `image_size` | `180px` | Size of all images in the team |
| `image_radius` | `50%` | Border radius of all images in the team. `50%` gives a circle and `0` gives square corners |
| `gap` | `1rem` | Space between members, such as `40px` or `2em`. A number without a unit is in pixels. The default is `0.85rem` in RevealJS |
| `align` | `left` | Position of the team: `left`, `center` or `right` |
| `columns` | fits the page | Number of members per row. Images shrink to fit, and wrap to fewer per row on narrow screens |
| `name_class` | none | CSS classes added to the names |
| `image_class` | none | CSS classes added to the images |
| `description_class` | none | CSS classes added to the descriptions |

For a single inline member, `name`, `image`, `description`, `name_url`, `image_url`, `links` (as JSON) and `id` are also shortcode arguments. They can't be combined with `items`.

### Links

The icons are always shown in this order. A full URL can be used for all of them.

| Link | Value | Becomes |
|---|---|---|
| `email` | `koa@example.com` | `mailto:koa@example.com` |
| `website` | `https://example.com` | unchanged |
| `github` | `octocat` | `https://github.com/octocat` |
| `linkedin` | `koa-amin` | `https://www.linkedin.com/in/koa-amin` |
| `orcid` | `0000-0002-1825-0097` | `https://orcid.org/0000-0002-1825-0097` |

## Limitations

- Only HTML and RevealJS are supported. Other formats show nothing.
- `image_size` and `gap` can't be percentages.

## Acknowledgements

- [Generated Photos](https://generated.photos/) for the example portraits
- [Tabler Icons](https://tabler.io/icons) for the link icons, except ORCID
- [Quarto](https://quarto.org/) for the publishing framework

---

2027 • Roy Francis
