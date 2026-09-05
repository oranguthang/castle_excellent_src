; Overlapping completion, title, and castle-map palettes
; CPU range $C4FD-$C53C
; Generated deterministically from pinned Ghidra/GhidraNes facts
; Keep byte-identical through make verify

CompletionPaletteData:
    .incbin "assets/generated/palettes/completion.bin", $0, $10  ; rom-asset .byte

TitlePaletteData:
    .incbin "assets/generated/palettes/title-castle-excellent-japan-hsp-05.bin", $0, $10  ; rom-asset .byte

CastleMapPaletteData:
    .incbin "assets/generated/palettes/castle-map.bin", $0, $10  ; rom-asset .byte
    .incbin "assets/generated/palettes/castle-map.bin", $10, $10  ; rom-asset .byte
