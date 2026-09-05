; Gameplay room background and sprite palette
; CPU range $C53D-$C55C
; Generated deterministically from pinned Ghidra/GhidraNes facts
; Keep byte-identical through make verify

RoomPaletteData:
    .incbin "assets/generated/palettes/rooms.bin", $0, $10  ; rom-asset .byte
    .incbin "assets/generated/palettes/rooms.bin", $10, $10  ; rom-asset .byte
