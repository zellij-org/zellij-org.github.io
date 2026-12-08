---
author: "Aram Drevekenin"
authorlink: "https://hachyderm.io/@imsnif"
date: 2026-12-08
linktitle: "Our position on Rex and Superlogical"
type:
- post
- posts
title: "Our position on Rex and Superlogical"
images: ["/img/community_supported_venture_capital.png"]
alttext: "A terminal window showing the Python expression community_supported > venture_capital evaluating to True, with the comment: Answerable to users, not investors."
description: "Zellij's official position on Rex, a closed-source, venture-capital-backed terminal and multiplexer, and why we believe open, community-funded software matters."
tags: ["announcement", "community", "open-source"]
weight: 10
---

A lot of people have been asking us about Rex and Superlogical, especially about the claims its founders make in regards to Zellij.

Zellij is an open-source terminal and multiplexer, developed and funded by its community. Rex is a new closed-source terminal and multiplexer created by Superlogical, a venture-capital-backed company. We believe the difference between those two models matters to users, and this post explains why.

Some of Rex's creators and funders are well-established names in our ecosystem and understandably, they use that influence to market their product[^1][^2][^3]. When discussing other tools in the ecosystem such as Zellij, they have repeatedly presented their tool as superior and have echoed their goal in making the other tools become obsolete[^4] and replaced by their own.

We welcome the diversity of tools in the ecosystem, happy about the innovation in the terminal tooling space that has seen a renaissance in recent years. If this were just another tool, we would have done what we've always done: remain silent, create great software and welcome the healthy choice it affords users. Given the influence and funding behind this commercial product, and since its creators have compared it to Zellij by name, we have decided to issue our official position.

## Technical

### Rex brings some great ideas and refreshing approaches to the table, but is not the architectural break its creators describe

Rex and its creators have brought some valuable and needed change to the ecosystem. Their OSC 7501 protocol, for example, which lets terminal programs tell users when they need their attention, is a fantastic and much-needed breath of fresh air. Zellij has adopted it fully and built its attention inbox around it.

Otherwise, and despite its creators' claims, we find that Rex offers no fundamental capability Zellij and similar tools don't already provide. Its advertised differentiators are polish and tweaks that we believe will quickly spread into the ecosystem at large. Its creators clearly have an eye for detail: its native iOS client looks great and solves real usability problems on mobile. Its ideas regarding individual scrollback for each multiplayer client are interesting and its proposed solution innovative, but that solution refines multiplayer rather than adding a new capability. It is not the architectural break its creators describe.

### This sort of architecture already exists in the ecosystem and has for a while

Rex is described by its creators as a new, innovative terminal architecture, in which different clients render different screens, UI components and operational state, allowing a true multiplayer experience. Zellij has been doing much of this for years with its built-in multiplayer capabilities and client-agnostic plugin ecosystem. The creators of Rex present this as open to any program that implements their protocols or uses their client, through their libghostty integration. In practice and at the time of writing, both seem to be under their own control.

Rex also presents itself as an innovative fusion of protocol and presentation: a terminal presentation layer and a state-management and parsing solution in one. This prevents the infamous "double-parsing" issue with terminal multiplexers, where data streams from the pty are parsed once for the multiplexer's own state and again for the wrapping terminal's state. Zellij recently [released a built-in terminal](https://zellij.dev/news/terminal-inbox-session-previews/) that solves the double-parsing problem without the added architectural complexity. There have been many other similar solutions in the ecosystem for years, our favorite example is the much-underrated [WezTerm](https://github.com/wezterm/wezterm).

## Business, community and the ecosystem

### Closed-source, no stated business plan

Rex is, at the time of writing, a closed-source terminal with no officially stated business plan. Its users are being asked to install an opaque application on their machines without transparency about what role they will play in its creators' profit model. While there have been pledges that Rex will always remain free and collect no telemetry, these pledges fall short without an understanding of how its parent company plans to turn a profit. This sort of risk is one thing when dealing with an online service accessed through the safety of a browser sandbox, and quite another when dealing with a daily driver run on users' personal machines and servers.

### There to serve investors first

Even if the creators of Rex decide to open-source their code, their product will remain one created by a commercial, venture-capital-backed company: controlled by employees and stakeholders, and answerable to investors who will, at least some day, expect a return on their investment. We believe this is an inherently poor way of creating software compared to a truly open-source project run and funded either by a benevolent foundation or by sponsorships from its community. Rex is built on libghostty, which is owned by a non-profit. But libghostty is governed by a single final decision-maker who is also a founder of the company building Rex on top of it[^5]. A non-profit structure protects a project from being sold, it does not keep it from being steered.

### Community-run projects value diversity of ideas and do not need to dominate any market

Venture capital is built on the expectation of outsized returns, and that expectation pulls toward dominating a market rather than sharing it. Community-run projects have no such pressure: they can value a diversity of solutions and ideas that don't need to live under the same umbrella. We believe the pressure toward market dominance is what we're seeing with Rex and Superlogical, in how the product is positioned against existing tools and in its creators' stated wish to see those tools disappear[^4]. Whatever its creators intend today, and even if they open-source their product, those incentives will not go away.

We believe that Superlogical and Rex will succeed only temporarily, as other VC tech often does. We will continue to stand for the alternative: software that is open, community-driven and accountable to its users.

## What can you do?

We believe the best way to keep our ecosystem free, open-source and community-driven is through user and developer choice: user choice in the software we use, and developer choice in the software to which we contribute our labor. Zellij offers you both.

Zellij does everything fundamental Rex does, is open-source and is developed by its community. It is geared toward beginners and power-users alike. Today, Zellij offers:

- **A built-in terminal on Linux, macOS and Windows**, which can also run inside any terminal you already use
- **A web client with a mobile interface**, so you can reach your sessions from any device
- **Multiplayer sessions**, with an independent cursor for each user
- **A plugin ecosystem** built on sandboxed WebAssembly, so plugins can be written in many languages
- **An attention inbox** built on OSC 7501, supported out of the box by Claude Code, Codex, OpenCode and others

**And much more**: [become productive in under 5 minutes](https://zellij.dev/tutorials/zellij-terminal/).

Try it, and welcome it into your workflow. If you find gaps in features or capabilities, let us know, and consider contributing to the project by developing them yourself or helping us do so. If you'd like to see Zellij remain independent and community-funded, please consider [supporting its development](https://github.com/sponsors/imsnif).

We would love to see you around.

[^1]: <https://x.com/mitchellh/status/2082936029426892960>
[^2]: <https://x.com/mitchellh/status/2095218879714996629> (The two issues raised in this thread have been addressed in Zellij 0.46. We welcome such reports on our issue tracker in the future.)
[^3]: <https://x.com/mitchellh/status/2128264539456278960>
[^4]: <https://www.youtube.com/watch?v=o-qtso47ECk&t=117s>
[^5]: <https://ghostty.org/docs/sponsor#governance-and-licensing>
