# Infrared documentation

This directory documents the IR commands Remate needs to store and send. The mobile app communicates over Bluetooth with an ESP32-C3 device that receives and transmits IR signals.

## `references/`

Keep source material here, whether raw or preprocessed. This includes repositories, datasheets, web pages, captures, and extracted tables. Start with the two Arduino IR libraries already in the directory, [Arduino-IRremote](references/Arduino-IRremote/) and [IRremoteESP8266](references/IRremoteESP8266/).

Record the source title and origin URL, along with the revision or retrieval date when available. For preprocessed material, record what was extracted or transformed. Cite the relevant local file, symbol, or section from the protocol and catalog entries that use it.

## `protocol/`

Keep one document per protocol. Use `xxxx_protocol_name.md`, where `xxxx` is a stable four-digit identifier and the name is lowercase with underscores. Reserve `0000_toc.md` for the [protocol table of contents](protocol/0000_toc.md) and update it when entries are added, renamed, or removed.

### Required Markdown layout

Use this template for every protocol document. Replace the title and bracketed instructions with protocol-specific content. Keep all section headings verbatim and in this order. Use paragraphs, lists, tables, and code blocks within the sections. If a section does not apply, write `Not applicable.` If the available sources do not establish a detail, mark it `Unknown` or `Unverified`.

Begin the Overview with `**Statefulness:** Stateful.` or `**Statefulness:** Stateless.` Use `Stateful` whenever a documented command carries a device settings snapshot or requires tracking device or remote state between independent actions, such as a press toggle. Classify hybrid and partially stateless protocols as `Stateful` and explain which actions carry or depend on state. Use `Stateless` for self-contained commands, including fixed power toggles and relative actions such as Volume Up. Repeat handling within one held press and encoding state within one frame do not by themselves change the classification. For waveform replay formats, classify the format itself and note that the wrapped signal can carry state. Flag provisional classifications where the sources expose only raw payloads. Copy the label to the protocol table of contents.

```markdown
# <Protocol Name>

## Overview

**Statefulness:** [Stateful or Stateless].

[Summarize what the protocol controls and identify any documented variants.]

## Signal and Timing

[Specify carrier frequency, duty cycle, mark and space durations, symbol encoding, and gaps between frames.]

## Frame Layout

[Describe frame lengths, field order and widths, bit and byte order, and the placement of any integrity fields.]

## Commands and Buttons

[List supported buttons, command names and values, and their effects. Indicate which commands depend on device state.]

## Device State

[Describe state fields, allowed values, and how button presses change them. Explain which state fields are sent in each frame.]

## Encoding and Transmission

[Explain how to build and transmit a frame from a command or state. Include checksum or integrity calculations, byte-to-pulse conversion, repeat behavior, and a sourced example when available.]

## References

[List every source cited in the document with a link and its relevant location.]
```

**Keep `## References` as the final section.** Use the source title as the link text, link to the local copy under `references/`, and include the relevant page, section, file, or symbol when available so readers can find the evidence quickly.

## `catalog/`

Map brands to the protocols their devices and remotes use. Keep one document per brand, such as Daikin, Samsung, Toshiba, or TCL. Use `xxxx_brand_name.md` with a stable four-digit identifier and a lowercase, underscore-separated brand name. Reserve `0000_toc.md` for the [catalog table of contents](catalog/0000_toc.md) and update it when entries are added, renamed, or removed.

### Required Markdown layout

Use this template for every brand document. Replace the title and bracketed instructions with brand-specific content. Keep all section headings and table columns verbatim and in this order.

```markdown
# <Brand Name>

## Overview

[Summarize the device categories and families covered by the available sources.]

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| [Family] | [Device model identifiers] | [Remote model identifiers] | [Link to protocol document] | [Source citation and location] |

## References

[List every source cited in the document with a link and its relevant location.]
```

Use one row per source-supported mapping and group models in a row only when the evidence supports the same protocol for all of them. Write `Unknown` for device families or model identifiers that the source does not identify. Link each protocol to its document in `protocol/` and cite the specific evidence for the mapping.

Use a broad, consistent label in the Device Family column. For example, use `Television` for LCD televisions and `Air conditioner` for split-system and window units. Keep model and series identifiers or other qualifiers in the Device Models or Evidence columns. Use the same family labels in the catalog table of contents.

**Keep `## References` as the final section.** Use the source title as the link text, link to the local copy under `references/`, and include the relevant page, section, file, or symbol when available.
