---
description: How to write a layout file with panes, tabs, templates, and plugins.
---

# Creating a Layout

Quickstart:
```bash
$ zellij setup --dump-layout default > /tmp/my-quickstart-layout-file.kdl
```

The layout structure is nested under a global `layout` node.

Within it are several possible node types:

- [`pane`](#panes) - the basic building blocks of the layout, can represent shells, commands, plugins or logical containers for other `pane`s.
- [`tab`](#tabs) - represents a navigational Zellij tab and can contain `pane`s
- [`pane_template`](#pane-templates) - define new nodes equivalent to `pane`s with additional attributes or parameters.
- [`tab_template`](#tab-templates) - define new nodes equivalent to `tab`s with additional attributes or parameters.

### Panes
`pane` nodes are the basic building blocks of a layout.

They could represent standalone panes:
```javascript
layout {
    pane // panes can be bare
    pane command="htop" // panes can have arguments on the same line
    pane {
        // panes can have arguments inside child-braces
        command "exa"
        cwd "/"
    }
    pane command="ls" { // or a mixture of same-line and child-braces arguments
        cwd "/"
    }
}
```

They could also represent logical containers:
```javascript
layout {
    pane split_direction="vertical" {
        pane
        pane
    }
}
```

**Note**: if panes represent logical containers, all their arguments should be specified on their title line.

#### split_direction
`split_direction` is a pane argument that indicates whether its children will be laid out vertically or horizontally.

**Possible values:** `"vertical"` | `"horizontal"`

**Default value if omitted:** `"horizontal"`

eg.
```javascript
layout {
    pane split_direction="vertical" {
        pane
        pane
    }
    pane {
        // value omitted, will be layed out horizontally
        pane
        pane
    }
}
```

**Note**: The `layout` node itself has a set value of "horizontal". It can be changed by adding a logical pane container:

```javascript
layout {
    pane split_direction="vertical" {
        pane
        pane
    }
}
```

#### size
`size` is a pane argument that represents the fixed or percentage space taken up by this pane inside its logical container.

**Possible values:** quoted percentages (eg. "50%") | fixed values (eg. 1)

**Note**: specifying fixed values that are not `unselectable` plugins is **currently unstable** and might lead to unexpected behaviour when resizing or closing panes. Please see [this issue](https://github.com/zellij-org/zellij/issues/1758).

eg.
```javascript
layout {
    pane size=5
    pane split_direction="vertical" {
        pane size="80%"
        pane size="20%"
    }
    pane size=4
}
```

#### borderless
`borderless` is a pane argument indicating whether a pane should have a frame or not.

**Possible values:** true | false

**Default value if omitted:** false

eg.
```javascript
layout {
    pane borderless=true
    pane {
        borderless true
    }
}
```

#### focus
`focus` is a pane argument indicating whether a pane should have focus on startup.

**Possible values:** true | false
**Default value if omitted:** false

**Note**: specifying multiple panes with focus will result in the first one of them being focused.

eg.
```javascript
layout {
    pane focus=true
    pane {
        focus true
    }
}
```

#### name
`name` is a string pane argument to change the default pane title.

**Possible values:** "a quoted string"

eg.
```javascript
layout {
    pane name="my awesome pane"
    pane {
        name "my amazing pane"
    }
}
```
#### cwd
A pane can have a `cwd` argument, pointing to its Current Working Directory.

**Possible values:** "/path/to/some/folder", "relative/path/to/some/folder"

**Note**: If the `cwd` is a relative path, it will be appended to its containers' cwd [read more about cwd composition](#cwd-composition)

eg.
```javascript
layout {
    pane cwd="/"
    pane {
        command "git"
        args "diff"
        cwd "/path/to/some/folder"
    }
}
```

#### command
`command` is a string (path) to an executable that should be run in this pane instead of the default shell.

**Possible values:** "/path/to/some/executable" | "executable" (the latter should be accessible through PATH)

eg.
```javascript
layout {
    pane command="htop"
    pane {
        command "/usr/bin/btm"
    }
}
```



##### args
A pane with a `command` can also have an `args` argument. This argument can include one or more strings that will be passed to the command as its arguments.

**Possible values:** "a" "series" "of" "quoted" "strings"

**Note**: `args` must be inside the `pane`'s child-braces and cannot be specified on the same line as the pane.

eg.
```javascript
layout {
    pane command="tail" {
        args "-f" "/path/to/my/logfile"
    }

    // Hint: include "quoted" shell arguments as a single argument:
    pane command="bash" {
        args "-c" "tail -f /path/to/my/logfile"
    }

}
```

##### close_on_exit
A pane with a `command` can also have a `close_on_exit` argument. If true, this pane will close immediately when its command exits - instead of the default behaviour which is to give the user a chance to re-run it with ENTER and see its exit status

**Possible values:** true | false

eg.
```javascript
layout {
    pane command="htop" close_on_exit=true
}
```

##### start_suspended
A pane with a `command` can also have a `start_suspended` argument. If true, this pane will not immediately run the command on startup, but rather display a message inviting the user to press `<ENTER>` to first run the command. It will then behave normally. This can be useful when starting a layout with lots of commands and not wanting all of them to immediately run.

**Possible values:** true | false

eg.
```javascript
layout {
    pane command="ls" start_suspended=true
}
```

#### edit
`edit` is a string (path) to a file that will be opened using the editor specified in the `EDITOR` or `VISUAL` environment variables. This can alternatively also be specified using the `scrollback_editor` config variable.

**Possible values:** "/path/to/some/file" | "./relative/path/from/cwd"

**Note**: If the value is a relative path, it will be appended to its containers' cwd [read more about cwd composition](#cwd-composition)

eg.
```javascript
layout {
    pane split_direction="vertical" {
        pane edit="./git_diff_side_a"
        pane edit="./git_diff_side_b"
    }
}
```

#### plugin
`plugin` is a pane argument the points to a Zellij plugin to load. Currently is is only possible to specify inside the child-braces of a pane followed by a URL `location` in quoted string.

**Possible values:** `zellij:internal-plugin` | `file:/path/to/my/plugin.wasm` | a [plugin alias](./plugin-aliases.md) (eg. `tab-bar`)

eg.
```
layout {
    pane {
        plugin location="zellij:status-bar"
    }
}
```

**Note**: the tab-bar, status-bar and compact-bar are a single built-in plugin, `zellij:bars`, that is told which bar to draw with its `role` setting (`"tab-bar"` (the default), `"status-bar"` or `"compact-bar"`). The locations `zellij:tab-bar`, `zellij:status-bar` and `zellij:compact-bar` also work, and are mapped to `zellij:bars` with the matching role. The default configuration defines the `tab-bar`, `status-bar` and `compact-bar` aliases this way, so the bundled layouts use `plugin location="tab-bar"`:

```javascript
layout {
    pane size=1 borderless=true {
        plugin location="zellij:bars" {
            role "tab-bar"
        }
    }
    pane
    pane size=1 borderless=true {
        plugin location="status-bar"
    }
}
```

#### default_fg
`default_fg` is a pane argument that sets the default foreground color for the pane. The color is specified as a quoted string in hex (eg. `"#00e000"`) or rgb notation (eg. `"rgb:00/e0/00"`).

**Possible values:** `"#rrggbb"` | `"rgb:rr/gg/bb"`

eg.
```javascript
layout {
    pane default_fg="#00e000"
    pane {
        default_fg "#ff5500"
    }
}
```

#### default_bg
`default_bg` is a pane argument that sets the default background color for the pane. The color is specified as a quoted string in hex (eg. `"#001a3a"`) or rgb notation (eg. `"rgb:00/1a/3a"`).

**Possible values:** `"#rrggbb"` | `"rgb:rr/gg/bb"`

eg.
```javascript
layout {
    pane default_bg="#001a3a"
    pane {
        default_bg "rgb:00/1a/3a"
        default_fg "#ffffff"
    }
}
```

These properties can be used together to create visually distinct panes (e.g., to highlight a specific command pane or to differentiate between environments). They can also be set at runtime via the `SetPaneColor` keybinding action or `zellij action set-pane-color` CLI command.

#### border_style
A pane can have its own border line style, which takes precedence over the [`border_style`](./options.md#border_style) and [`rounded_corners`](./options.md#rounded_corners) set in the configuration.

The available properties are:

- `border_style` - the line style of all four sides
- `border_top`, `border_right`, `border_bottom`, `border_left` - the line style of one side, taking precedence over `border_style`
- `rounded_corners` - whether to round the corners where thin lines (`single` or `dashed`) meet (true | false)

**Possible values for line styles:** `"single"` | `"double"` | `"heavy"` | `"dashed"` | `"heavy_dashed"`

`"light"` and `"normal"` are also accepted for `"single"`, and `"bold"` and `"thick"` for `"heavy"`. Unknown values are an error.

These properties can be used on tiled panes, on floating panes and in `pane_template`s. Properties given to a pane that uses a template are combined with the template's own.

eg.
```javascript
layout {
    pane border_style="double"
    pane border_style="single" border_top="heavy" rounded_corners=false
    floating_panes {
        pane border_style="dashed"
    }
}
```

The border of an existing pane can be changed with `zellij action set-pane-border-style --pane-id <id> --border-style <style>`, where the style is either a single line style (eg. `"double"`) or a list of sides (eg. `"top:double,left:single,rounded"`).

#### attention_muted
If `true`, the pane starts muted: nothing it reports is shown in the [inbox](./inbox.md), on its frame or in the tab bar, and it raises no desktop notifications. It is still tracked, so unmuting it (eg. with `MutePane`, bound to `u` in `pane` mode) shows its current state.

**Possible values:** true | false

**Default value if omitted:** false

#### ignore_output
If `true`, the pane starts with its output ignored: only the "new output" note is hidden, while panes that need attention, failed commands and finished commands are still reported. At runtime this is toggled with `IgnorePaneOutput` (bound to `g` in `pane` mode).

**Possible values:** true | false

**Default value if omitted:** false

eg.
```javascript
layout {
    pane command="tail" attention_muted=true {
        args "-f" "/var/log/syslog"
    }
    pane command="cargo" ignore_output=true {
        args "watch"
    }
}
```

**Note**: `attention_muted` and `ignore_output` can be set on `pane` nodes (tiled or floating). They are not taken from `pane_template`s or from panes that use a template.

#### stacked
If `true`, this pane property dictates that the children panes of this pane will be arranged in a stack.

In a stack of panes, all panes except one have just one line - showing their title (and their scroll and exit code when relevant). The focused pane among these is displayed normally as any other pane.

Since `0.45.0`, a stack is rendered as a list of these one-line titles with the expanded pane pinned to the bottom of the stack, rather than expanded in place between the titles. The previous rendering can be restored by setting the [`stacked_pane_list`](./options.md#stacked_pane_list) option to `false`. The titles can also be shown in a single row, see [`stack_orientation`](#stack_orientation).

eg.
```javascript
layout {
    pane stacked=true {
        pane
        pane
        pane command="ls"
        pane command="htop"
        pane edit="src/main.rs"
    }
}
```

#### expanded
In the context of `stacked` panes, an `expanded` child will dictate that this pane in the stack should be the one expanded, rather than the lowest pane (the default).

eg.
```javascript
layout {
    pane stacked=true {
        pane
        pane expanded=true
        pane
        pane
    }
}
```

#### stack_orientation
A `stacked` pane can choose how its list of titles is shown: `"vertical"` shows the titles in a column, one per line, and `"horizontal"` shows them side by side in a single row at the top of the stack. A horizontal row is centered when it fits; when it does not, it scrolls so the selected title stays in view. Moving focus left and right moves through the titles, and clicking a title brings its pane forward.

**Possible values:** `"vertical"` | `"horizontal"`

**Default value if omitted:** the value of the [`stacked_pane_list_orientation`](./options.md#stacked_pane_list_orientation) option (`"vertical"` by default)

**Note**: `stack_orientation` can only be set on a pane with `stacked=true` (directly or through its template); otherwise loading the layout fails. It only has an effect while [`stacked_pane_list`](./options.md#stacked_pane_list) is enabled (the default).

eg.
```javascript
layout {
    pane split_direction="vertical" {
        pane command="nvim"
        pane stacked=true stack_orientation="horizontal" size="40%" {
            pane
            pane command="htop"
            pane command="cargo" {
                args "test"
            }
        }
    }
}
```

The orientation of a stack can also be switched at runtime with the `ToggleStackListOrientation` action (bound to `Shift s` in `pane` mode), with `zellij action toggle-stack-list-orientation [--pane-id <id>]`, or from the right-click menu of the stack's titles ("Show titles in a row" / "Show titles in a column"). The orientation is kept when the session is [resurrected](./session-resurrection.md).

### Floating Panes
A `floating_panes` node can be included either at the root of the layout or inside a `tab` node. Panes nested in this node will be floating, and can be given `x`, `y`, `width` and `height` properties.

eg.
```javascript
layout {
    floating_panes {
        pane
        pane command="ls"
        pane {
            x 1
            y "10%"
            width 200
            height "50%"
        }
    }
}
```

`pane` nodes inside a `floating_panes` can have all the properties regular `pane` nodes have, except for children nodes or other irrelevant properties (eg. `split_direction`). `pane_templates` for these panes must not include these properties either.

#### `x`, `y`, `width`, `height`
These properties may be included inside floating `pane`s. They can be either a fixed number (characters from screen edge) or a percentage (recommended in case where the terminal window size is not known).

### Tabs
`tab` nodes can optionally be used to start a layout with several tabs.

**Note**: all tab arguments should be specified on its title line. The child-braces are reserved for its child panes.

**Note**: properties that belong to a tab (`name`, `split_direction` and `hide_floating_panes`) cannot be placed on the `layout` node itself when the layout also contains explicit `tab` nodes - they must be placed on each `tab` node. Doing otherwise is an error, and Zellij will point out which property should be moved where.

eg.
```javascript
layout {
    tab // a tab with a single pane
    tab {
        // a tab with three horizontal panes
        pane
        pane
        pane
    }
    tab name="my third tab" split_direction="vertical" {
        // a tab with a name and two vertical panes
        pane
        pane
    }
}
```

#### split_direction
Tabs can have a `split_direction` just like `pane`s. This argument indicates whether the tab's children will be laid out vertically or horizontally.

**Possible values:** `"vertical"` | `"horizontal"`

**Default value if omitted:** `"horizontal"`

eg.
```javascript
layout {
    tab split_direction="vertical" {
        pane
        pane
    }
    tab {
        // if omitted, will be "horizontal" by default
        pane
        pane
    }
}
```

#### focus
Tabs can have a `focus` just like `pane`s. This argument indicates whether a tab should have focus on startup.

**Possible values:** true | false

**Default value if omitted:** false

**Note**: only one tab can be focused.

eg.
```javascript
layout {
    tab {
        pane
        pane
    }
    tab focus=true {
        pane
        pane
    }
}
```

#### name
Tabs can have a `name` just like `pane`s. This argument is a string to change the default tab title.

**Possible values:** "a quoted string"

eg.
```javascript
layout {
    tab name="my awesome tab"
    tab name="my amazing tab" {
        pane
    }
}
```


#### cwd
Tabs can have a `cwd` just like `pane`s - pointing to their Current Working Directory.
All panes in this tab will have this `cwd` prefixed to their own `cwd` (if they have one) or start in this `cwd` if they don't.

**Possible values:** "/path/to/some/folder", "relative/path/to/some/folder"

**Note**: If the `cwd` is a relative path, it will be appended to its containers' cwd [read more about cwd composition](#cwd-composition)

eg.
```javascript
layout {
    tab name="my amazing tab" cwd="/tmp" {
        pane // will have its cwd set to "/tmp"
        pane cwd="foo" // will have its cwd set to "/tmp/foo"
        pane cwd="/home/foo" // will have its cwd set to "/home/foo", overriding the tab cwd with its absolute path
    }
}
```

#### hide_floating_panes
If set, all floating panes defined in this tab will be hidden on startup.

eg.
```javascript
tab name="Tab #1" hide_floating_panes=true {
    pane
    pane
    floating_panes { // will start hidden
        pane
        pane
    }
}
```

#### attention_muted
If set, the tab starts muted: nothing its panes report is shown in the [inbox](./inbox.md) or the tab bar, and they raise no desktop notifications. At runtime this is toggled with `MuteTab` (bound to `u` in `tab` mode).

**Possible values:** true | false

**Default value if omitted:** false

eg.
```javascript
layout {
    tab name="logs" attention_muted=true {
        pane command="journalctl" {
            args "-f"
        }
    }
    tab name="work"
}
```

**Note**: this property is read from `tab` nodes, and not from `tab_template`s.

### Templates
Templates can be used avoid repetition when creating layouts.
Each template has a name that should be used directly as a node name instead of "pane" or "tab".

#### Pane Templates
Pane templates can be used to shorten pane attributes:
```javascript
layout {
    pane_template name="htop" {
        command "htop"
    }
    pane_template name="htop-tree" {
        command "htop"
        args "--tree"
        borderless true
    }
    // the below will create a template with four panes
    // the top and bottom panes running htop and the two
    // middle panes running "htop --tree" without a pane frame
    htop
    htop-tree
    htop-tree
    htop
}
```

Pane templates with the `command` attribute can take the `args` and `cwd` of their consumers:

```javascript
layout {
    pane_template name="follow-log" command="tail"
    follow-log {
        args "-f" "/tmp/my-first-log"
    }
    follow-log {
        args "-f" "my-second-log"
        cwd "/tmp"
    }
}
```
**Note**: the above only works for direct consumers and not other templates.

Pane templates can be used as logical containers. In this case a special `children` node must be specified to indicate where the child panes should be inserted.

**Note**: the `children` node can be nested inside `pane`s but not inside other `pane_template`s.

```javascript
layout {
    pane_template name="vertical-sandwich" split_direction="vertical" {
        pane
        children
        pane
    }
    vertical-sandwich {
        pane command="htop"
    }
}
```

Pane templates can include other pane templates.

```javascript
layout {
    pane_template name="vertical-sandwich" split_direction="vertical" {
        pane
        children
        pane
    }
    pane_template name="vertical-htop-sandwich" {
        vertical-sandwich {
            pane command="htop"
        }
    }
    pane_template name="vertical-htop-sandwich-below" split_direction="horizontal" {
        children
        vertical-htop-sandwich
    }
    vertical-htop-sandwich
    vertical-htop-sandwich-below {
        pane command="exa"
    }
}
```

The `children` node should be thought of as a placeholder for the pane using this template. 

This:

```javascript
layout {
    pane_template name="my_template" {
        pane
        children
        pane
    }
    my_template split_direction="vertical" {
        pane
        pane
    }
}
```

Will be translated into this:

```javascript
layout {
    pane {
        pane
        pane split_direction="vertical" {
            pane
            pane
        }
        pane
    }
}
```

#### Tab Templates
Tab templates, similar to pane templates, help avoiding repetition when defining tabs. Like `pane_templates` they can include a `children` block to indicate where their child panes should be inserted.

**Note**: for the sake of clarity, arguments passed to `tab_template`s can only be specified on their title line.

```javascript
layout {
    tab_template name="ranger-on-the-side" {
        pane size=1 borderless=true {
            plugin location="zellij:compact-bar"
        }
        pane split_direction="vertical" {
            pane command="ranger" size="20%"
            children
        }
    }
    ranger-on-the-side name="my first tab" split_direction="horizontal" {
        pane
        pane
    }
    ranger-on-the-side name="my second tab" split_direction="vertical" {
        pane
        pane
    }
}
```

##### Default Tab Template
There is a special `default_tab_template` node that can be used just like a regular `tab_template` node, but that would apply to all `tab`s in the template as well as all new tabs opened in the session.

**Note**: the `default_tab_template` will not apply to tabs using other `tab_template`s.

**Another note**: if no `tab`s are specified, the whole layout is treated as a `default_tab_template`.

```javascript
layout {
    default_tab_template {
        // the default zellij tab-bar and status bar plugins
        pane size=1 borderless=true {
            plugin location="zellij:tab-bar"
        }
        children
        pane size=2 borderless=true {
            plugin location="zellij:status-bar"
        }
    }
    tab // the default_tab_template
    tab name="second tab" // the default_tab_template with a custom tab name
    tab split_direction="vertical" { // the default_tab_template with three vertical panes between the plugins
        pane
        pane
        pane
    }
}
```

### `new_tab_template`
This is a logical tab-like node that will only be used as a blueprint to open new tabs. It can be useful when one would like to define a few initial tabs, but use a different template for opening new tabs.

### `cwd` Composition

When a relative `cwd` property is specified in a node, it is appended to its container node's cwd in the follwing order:

1. `pane`
2. `tab`
3. [global cwd](#global-cwd)
4. The `cwd` where the command was executed

eg.
```javascript
layout {
    cwd "/hi"
    tab cwd="there" {
        pane cwd="friend" // opened in /hi/there/friend
    }
}
```

### Global `cwd`
The `cwd` property can also be specified globally on the `layout` node itself.

Doing this would make all panes in this layout start in this cwd unless they have an absolute path.

Eg. 
```javascript
layout {
    cwd "/home/aram/code/my-project"
    pane cwd="src" // will be opened in /home/aram/code/my-project/src
    pane cwd="/tmp" // absolute paths override the global cwd, this will be opened in /tmp
    pane command="cargo" {
        args "test"
        // will be started in /home/aram/code/my-project
    }
}
```

### `session_attention_muted`
Setting `session_attention_muted=true` on the `layout` node starts the whole session muted: all of its panes behave as if they were muted (see [`attention_muted`](#attention_muted)), so nothing in the session is shown in the [inbox](./inbox.md) or raises desktop notifications. At runtime this is toggled with `MuteSession` (bound to `u` in `session` mode).

**Note**: this must be written on the `layout` line itself. Written as a child node it is reported as an unknown layout node.

eg.
```javascript
layout session_attention_muted=true {
    pane
}
```

### Bars
Plugin panes that sit along the top or bottom edge of the screen are treated as bars. A pane counts as a bar when it runs a plugin, is not selectable or has no border (eg. `borderless=true`), spans the full width of the screen, and touches its top or bottom edge.

- Several bars side by side on the same edge are all left out of the area used for fullscreen and floating panes, not only a single full-width bar.
- Bars can be hidden while Zellij runs with the `ToggleBars` action (bound to `Shift z` in `pane` mode), or when a session starts with the [`bars_hidden_on_start`](./options.md#bars_hidden_on_start) option. A hidden bar gives its space to the other panes. Bars are named by their plugin alias (eg. `tab-bar`), by their `role` (for `zellij:bars`) or by their plugin location.
- A plugin used as a bar can give its row back to the neighboring panes while it has nothing to draw, using the [`set_self_collapsed`](./plugin-api-commands.md#set_self_collapsed) plugin command. The pane keeps its place in the layout and gets its original size back when it expands again.
