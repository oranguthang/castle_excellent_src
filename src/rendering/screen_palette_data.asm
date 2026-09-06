; Overlapping completion, title, and castle-map palettes
; CPU range $C4FD-$C53C
; Generated deterministically from pinned Ghidra/GhidraNes facts
; Keep byte-identical through make verify

CompletionPaletteData:
    .incbin "assets/generated/palettes/completion.bin", $0, $10  ; rom-asset .byte

TitlePaletteData:
.if CASTLEQUEST_USA
    .incbin "assets/generated/palettes/title-castlequest-usa.bin", $0, $10  ; rom-asset .byte
.else
    .incbin "assets/generated/palettes/title-castle-excellent-japan-hsp-05.bin", $0, $10  ; rom-asset .byte
.endif

CastleMapPaletteData:
    .incbin "assets/generated/palettes/castle-map.bin", $0, $10  ; rom-asset .byte
    .incbin "assets/generated/palettes/castle-map.bin", $10, $10  ; rom-asset .byte
