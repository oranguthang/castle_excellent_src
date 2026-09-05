; Sound-effect period, volume, and length tables
; CPU range $C429-$C43C
; Generated deterministically from pinned Ghidra/GhidraNes facts
; Keep byte-identical through make verify

TriangleSoundEffect2PeriodLow:
    .incbin "assets/generated/audio/stepped-sfx.bin", $0, $4  ; rom-asset .byte

InventorySoundEffectPeriodLow:
    .incbin "assets/generated/audio/stepped-sfx.bin", $4, $4  ; rom-asset .byte

NoiseSoundEffect4Volume:
    .incbin "assets/generated/audio/stepped-sfx.bin", $8, $4  ; rom-asset .byte

NoiseSoundEffect4Period:
    .incbin "assets/generated/audio/stepped-sfx.bin", $C, $4  ; rom-asset .byte

NoiseSoundEffect4Length:
    .incbin "assets/generated/audio/stepped-sfx.bin", $10, $4  ; rom-asset .byte
