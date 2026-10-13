; Music selection, stream engine, tables, and MML data
; CPU range $B875-$C20C
; Generated deterministically from pinned Ghidra/GhidraNes facts
; Keep byte-identical through make verify

LoadAudioTrackSet0:
    LDX #AudioTrackSet0Offset
    BEQ GuardAudioTrackLoadDuringDemo

LoadAudioTrackSet1:
    LDX #AudioTrackSet1Record - AudioTrackTable
    BNE GuardAudioTrackLoadDuringDemo

LoadAudioTrackSet2:
    LDX #AudioTrackSet2Record - AudioTrackTable
    BNE GuardAudioTrackLoadDuringDemo

LoadAudioTrackSet3:
    LDX #AudioTrackSet3Record - AudioTrackTable
    BNE GuardAudioTrackLoadDuringDemo

LoadAudioTrackSet4:
    LDX #AudioTrackSet4Record - AudioTrackTable
    BNE GuardAudioTrackLoadDuringDemo

LoadAudioTrackSet5:
    LDX #AudioTrackSet5Record - AudioTrackTable
    BNE LoadAudioTrackSetByOffset

LoadAudioTrackSet7:
    LDX #AudioTrackSet7Record - AudioTrackTable

GuardAudioTrackLoadDuringDemo:
    LDA DemoPlaybackActive
    BEQ LoadAudioTrackSetByOffset
    RTS

LoadAudioTrackSetByOffset:
    LDA AudioTrackTable,X
    STA AudioStreamPointerLo
    LDA AudioTrackTable + 1,X
    STA AudioStreamPointerHi
    LDA AudioTrackTable + 2,X
    STA AudioPulse2StreamPointerLo
    LDA AudioTrackTable + 3,X
    STA AudioPulse2StreamPointerHi
    LDA AudioTrackTable + 4,X
    STA AudioTriangleStreamPointerLo
    LDA AudioTrackTable + 5,X
    STA AudioTriangleStreamPointerHi
    LDA AudioTrackTable + 6,X
    STA AudioPulseParameters
    LDA AudioTrackTable + 7,X
    STA AudioPulse2TrackParameters
    LDA #AudioTrackInitialTicks
    STA AudioStreamTicksRemaining
    STA AudioPulse2TicksRemaining
    STA AudioTriangleTicksRemaining
    RTS

AudioTrackTable:
    .addr MusicMmlData
    .addr Track0Pulse2MusicStream
    .addr Track0TriangleMusicStream
    .byte $BF, $BB

AudioTrackSet1Record:
    .addr Track1Pulse1MusicStream
    .addr Track1Pulse2MusicStream
    .addr Track1TriangleMusicStream
    .byte $BF, $BB

AudioTrackSet2Record:
    .addr Track2PulseMusicStream
    .addr Track2PulseMusicStream
    .addr Track2TriangleMusicStream
    .byte $A9, $A9

AudioTrackSet3Record:
    .addr Track3Pulse1MusicStream
    .addr Track3Pulse2MusicStream
    .addr Track3TriangleMusicStream
    .byte $2F, $2B

AudioTrackSet4Record:
    .addr Track4Pulse1MusicStream
    .addr Track4Pulse2MusicStream
    .addr Track4TriangleMusicStream
    .byte $3F, $3B

AudioTrackSet5Record:
    .addr Track5Pulse1MusicStream
    .addr Track5Pulse2MusicStream
    .addr Track5TriangleMusicStream
    .byte $3F, $BB

AudioTrackSet6Record:
    .word $0000
    .addr SharedTrack6And7MusicStream
    .addr SharedTrack6And7MusicStream
    .byte $02, $02

AudioTrackSet7Record:
    .addr SharedTrack6And7MusicStream
    .addr Track7Pulse2MusicStream
    .addr Track7TriangleMusicStream
    .byte $7F, $7F

StopAudioStreams:
    LDA #$00
    STA APU_STATUS
    STA AudioStreamPointerLo
    STA AudioStreamPointerHi
    STA AudioPulse2StreamPointerLo
    STA AudioPulse2StreamPointerHi
    STA AudioTriangleStreamPointerLo
    STA AudioTriangleStreamPointerHi
    RTS

ClearSoundEffectRequests:
    LDA #$00
    STA Pulse1SoundEffectRequest
    STA Pulse2SoundEffectRequest
    STA TriangleSoundEffectRequest
    STA NoiseSoundEffectRequest
    RTS

UpdateAudioStreams:
    LDX #$00
    JSR UpdateAudioStream
    LDX #$04
    JSR UpdateAudioStream
    LDX #$08

UpdateAudioStream:
    LDA AudioStreamPointerLo,X
    ORA AudioStreamPointerHi,X
    BNE TickActiveAudioStream
    RTS

TickActiveAudioStream:
    DEC AudioStreamTicksRemaining,X
    BEQ ReadAudioStreamCommand
    LDA AudioStreamTicksRemaining,X
    CMP #$03
    BNE ReturnFromAudioStreamUpdate
    JSR ReadChannelSoundRequest
    BNE ReturnFromAudioStreamUpdate
    CPX #$00
    BNE CheckPulse2GateMask
    LDA #$0E

CheckPulse2GateMask:
    CPX #$04
    BNE CheckTriangleGateMask
    LDA #$0D

CheckTriangleGateMask:
    CPX #$08
    BNE ApplyAudioChannelGate
    LDA #$0B

ApplyAudioChannelGate:
    STA APU_STATUS

ReturnFromAudioStreamUpdate:
    RTS

ReadAudioStreamCommand:
    LDA (AudioStreamPointerLo,X)
    BNE DispatchAudioStreamCommand
    JMP SkipStreamTerminator

DispatchAudioStreamCommand:
    JSR AdvanceAudioStream
    CMP #$6F
    BNE CheckTempoCommand
    LDA (AudioStreamPointerLo,X)
    JSR AdvanceAudioStream
    SEC
    SBC #$32
    STA AudioStreamOctaveOffset,X
    ASL A
    CLC
    ADC AudioStreamOctaveOffset,X
    ASL A
    ASL A
    STA AudioStreamOctaveOffset,X
    JMP ReadAudioStreamCommand

CheckTempoCommand:
    CMP #$74
    BNE CheckDefaultLengthCommand
    LDA (AudioStreamPointerLo,X)
    JSR AdvanceAudioStream
    SEC
    SBC #$30
    ASL A
    ASL A
    ASL A
    STA AudioTempoOffset
    JMP ReadAudioStreamCommand

CheckDefaultLengthCommand:
    CMP #$6C
    BNE CheckVolumeCommand
    LDA (AudioStreamPointerLo,X)
    JSR AdvanceAudioStream
    CMP #$40
    BNE CheckDefaultLength8
    LDA #$00
    BEQ StoreChannelDefaultLength

CheckDefaultLength8:
    CMP #$38
    BNE CheckDefaultLength4
    LDA #$01
    BNE StoreChannelDefaultLength

CheckDefaultLength4:
    CMP #$34
    BNE CheckDefaultLength2
    LDA #$02
    BNE StoreChannelDefaultLength

CheckDefaultLength2:
    CMP #$32
    BNE UseDefaultLength1
    LDA #$03
    BNE StoreChannelDefaultLength

UseDefaultLength1:
    LDA #$04

StoreChannelDefaultLength:
    CPX #$00
    BNE StorePulse2DefaultLength
    STA AudioPulse1DefaultLengthIndex

StorePulse2DefaultLength:
    CPX #$04
    BNE StoreTriangleDefaultLength
    STA AudioPulse2DefaultLengthIndex

StoreTriangleDefaultLength:
    CPX #$08
    BNE ReadNextAudioStreamCommand
    STA AudioTriangleDefaultLengthIndex

ReadNextAudioStreamCommand:
    JMP ReadAudioStreamCommand

CheckVolumeCommand:
    CMP #$76
    BNE CheckNoteCommand
    LDA (AudioStreamPointerLo,X)
    JSR AdvanceAudioStream
    JMP ReadAudioStreamCommand

CheckNoteCommand:
    CMP #$61
    BCC CheckRestCommand
    CMP #$68
    BCS CheckRestCommand
    SEC
    SBC #$61
    TAY
    LDA NoteSemitoneOffsets,Y
    CLC
    ADC AudioStreamOctaveOffset,X
    TAY
    LDA (AudioStreamPointerLo,X)
    CMP #$2B
    BNE CheckFlatAccidental
    INY
    JSR AdvanceAudioStream
    JMP BuildPeriodTableIndex

CheckFlatAccidental:
    CMP #$2D
    BNE BuildPeriodTableIndex
    DEY
    JSR AdvanceAudioStream

BuildPeriodTableIndex:
    INY
    TYA
    ASL A
    TAY
    JMP ProcessAudioEvent

CheckRestCommand:
    CMP #$72
    BEQ UseRestPeriod
    JMP ReadAudioStreamRestartPointer

UseRestPeriod:
    LDY #$00

ProcessAudioEvent:
    JSR ReadChannelSoundRequest
    BNE SelectChannelDefaultLength
    JSR ConfigureAudioChannel
    CPX #$08
    BNE WriteAudioChannelPeriod
    TYA
    BEQ WriteAudioChannelPeriod
    CLC
    ADC #$18
    TAY

WriteAudioChannelPeriod:
    LDA ApuPeriodTable,Y
    STA APU_PL1_LO,X
    LDA ApuPeriodTable + 1,Y
    STA APU_PL1_HI,X

SelectChannelDefaultLength:
    CPX #$00
    BNE SelectPulse2DefaultLength
    LDA AudioPulse1DefaultLengthIndex
    JMP LoadDefaultEventDuration

SelectPulse2DefaultLength:
    CPX #$04
    BNE SelectTriangleDefaultLength
    LDA AudioPulse2DefaultLengthIndex
    JMP LoadDefaultEventDuration

SelectTriangleDefaultLength:
    LDA AudioTriangleDefaultLengthIndex

LoadDefaultEventDuration:
    CLC
    ADC AudioTempoOffset
    TAY
    LDA NoteLengthTable,Y
    STA AudioStreamTicksRemaining,X
    LDA (AudioStreamPointerLo,X)
    CMP #$40
    BEQ CheckExplicitLength1
    CMP #$30
    BCC ApplyDottedDuration
    CMP #$3A
    BCS ApplyDottedDuration

CheckExplicitLength1:
    CMP #$31
    BNE CheckExplicitLength2
    LDY #$04

CheckExplicitLength2:
    CMP #$32
    BNE CheckExplicitLength4
    LDY #$03

CheckExplicitLength4:
    CMP #$34
    BNE CheckExplicitLength8
    LDY #$02

CheckExplicitLength8:
    CMP #$38
    BNE CheckExplicitLength16
    LDY #$01

CheckExplicitLength16:
    CMP #$40
    BNE LoadExplicitEventDuration
    LDY #$00

LoadExplicitEventDuration:
    TYA
    CLC
    ADC AudioTempoOffset
    TAY
    LDA NoteLengthTable,Y
    STA AudioStreamTicksRemaining,X
    JSR AdvanceAudioStream

ApplyDottedDuration:
    LDA (AudioStreamPointerLo,X)
    CMP #$2E
    BNE ReturnFromAudioEvent
    LDA AudioStreamTicksRemaining,X
    LSR A
    CLC
    ADC AudioStreamTicksRemaining,X
    STA AudioStreamTicksRemaining,X
    JSR AdvanceAudioStream

ReturnFromAudioEvent:
    RTS

SkipStreamTerminator:
    JSR AdvanceAudioStream

ReadAudioStreamRestartPointer:
    LDA (AudioStreamPointerLo,X)
    PHA
    JSR AdvanceAudioStream
    ORA (AudioStreamPointerLo,X)
    TAY
    LDA (AudioStreamPointerLo,X)
    PHA
    TYA
    BNE RestartAudioStream
    STA AudioStreamPointerLo,X
    STA AudioStreamPointerHi,X
    PLA
    PLA
    RTS

RestartAudioStream:
    PLA
    STA AudioStreamPointerHi,X
    PLA
    STA AudioStreamPointerLo,X
    JMP ReadAudioStreamCommand

ReadChannelSoundRequest:
    CPX #$00
    BNE ReadPulse2SoundRequest
    LDA Pulse1SoundEffectRequest
    RTS

ReadPulse2SoundRequest:
    CPX #$04
    BNE ReadTriangleSoundRequest
    LDA Pulse2SoundEffectRequest
    RTS

ReadTriangleSoundRequest:
    CPX #$08
    BNE ReturnInvalidChannelRequest
    LDA TriangleSoundEffectRequest
    RTS

ReturnInvalidChannelRequest:
    LDA #$FF
    RTS

AdvanceAudioStream:
    INC AudioStreamPointerLo,X
    BNE ReturnFromAdvanceAudioStream
    INC AudioStreamPointerHi,X

ReturnFromAdvanceAudioStream:
    RTS

UnreferencedLowercaseHexDigitDecodeBytes:
    .byte $C9, $3A, $B0, $04, $38, $E9, $30, $60, $E9, $57, $60

ConfigureAudioChannel:
    LDA #$0F
    STA APU_STATUS
    CPX #$00
    BNE ConfigurePulse2AudioChannel
    LDA AudioPulseParameters
    STA APU_PL1_VOL
    LDA #$08
    STA APU_PL1_SWEEP
    RTS

ConfigurePulse2AudioChannel:
    CPX #$04
    BNE ConfigureTriangleAudioChannel
    LDA AudioPulse2TrackParameters
    STA APU_PL2_VOL
    LDA #$08
    STA APU_PL2_SWEEP
    RTS

ConfigureTriangleAudioChannel:
    CPX #$08
    BNE ReturnFromConfigureAudioChannel
    LDA #$FF
    STA APU_TRI_LINEAR

ReturnFromConfigureAudioChannel:
    RTS

NoteSemitoneOffsets:
    .byte $09, $0B, $00, $02, $04, $05, $07

NoteLengthTable:
    .byte $05, $0A, $14, $28, $50, $01, $01, $01, $06, $0C, $18, $30, $60, $01, $01, $01
    .byte $07, $0E, $1C, $38, $70, $01, $01, $01, $08, $10, $20, $40, $80, $01, $01, $01
    .byte $09, $12, $24, $48, $90, $01, $01, $01, $0A, $14, $28, $50, $A0, $01, $01, $01
    .byte $0B, $16, $2C, $58, $B0, $01, $01, $01

ApuPeriodTable:
    .byte $00, $00, $B3, $06, $53, $06, $F8, $05, $A3, $05, $52, $05, $06, $05, $BE, $04
    .byte $7A, $04, $3A, $04, $FD, $03, $C4, $03, $8E, $03, $59, $03, $29, $03, $FC, $02
    .byte $D1, $02, $A9, $02, $83, $02, $5F, $02, $3D, $02, $1D, $02, $FE, $01, $E2, $01
    .byte $C7, $01, $AC, $01, $94, $01, $7E, $01, $68, $01, $54, $01, $41, $01, $2F, $01
    .byte $1E, $01, $0E, $01, $FF, $00, $F1, $00, $E3, $00, $D6, $00, $CA, $00, $BF, $00
    .byte $B4, $00, $AA, $00, $A0, $00, $97, $00, $8F, $00, $87, $00, $7F, $00, $78, $00
    .byte $71, $00, $6B, $00, $65, $00, $5F, $00, $5A, $00, $55, $00, $50, $00, $4B, $00
    .byte $47, $00, $43, $00, $3F, $00, $3C, $00, $38, $00, $35, $00, $32, $00, $2F, $00
    .byte $2D, $00, $2A, $00, $28, $00, $25, $00, $23, $00, $21, $00, $1F, $00, $1E, $00
    .byte $1C, $00

MusicMmlData:
    .incbin "assets/generated/audio/music-mml.bin", $0, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $10, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $20, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $30, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $40, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $50, $6  ; rom-asset .byte
    .addr MusicMmlData

Track0Pulse2MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $58, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $68, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $78, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $88, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $98, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $A8, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $B8, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $C8, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $D8, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $E8, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $F8, $D  ; rom-asset .byte
    .addr Track0Pulse2MusicStream

Track0TriangleMusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $107, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $117, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $127, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $137, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $147, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $157, $F  ; rom-asset .byte
    .addr Track0TriangleMusicStream

Track1Pulse1MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $168, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $178, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $188, $F  ; rom-asset .byte
    .addr Track1Pulse1MusicStream

Track1Pulse2MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $199, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $1A9, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $1B9, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $1C9, $7  ; rom-asset .byte
    .addr Track1Pulse2MusicStream

Track1TriangleMusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $1D2, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $1E2, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $1F2, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $202, $9  ; rom-asset .byte
    .addr Track1TriangleMusicStream

Track2PulseMusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $20D, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $21D, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $22D, $3  ; rom-asset .byte

UnreferencedMusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $230, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $240, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $250, $1  ; rom-asset .byte

Track2TriangleMusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $251, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $261, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $271, $5  ; rom-asset .byte

Track3Pulse1MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $276, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $286, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $296, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $2A6, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $2B6, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $2C6, $D  ; rom-asset .byte
    .addr Track3Pulse1MusicStream

Track3Pulse2MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $2D5, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $2E5, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $2F5, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $305, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $315, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $325, $D  ; rom-asset .byte
    .addr Track3Pulse2MusicStream

Track3TriangleMusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $334, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $344, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $354, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $364, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $374, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $384, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $394, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $3A4, $5  ; rom-asset .byte
    .addr Track3TriangleMusicStream

Track4Pulse1MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $3AB, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $3BB, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $3CB, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $3DB, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $3EB, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $3FB, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $40B, $9  ; rom-asset .byte

Track4Pulse2MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $414, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $424, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $434, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $444, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $454, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $464, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $474, $2  ; rom-asset .byte

Track4TriangleMusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $476, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $486, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $496, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $4A6, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $4B6, $4  ; rom-asset .byte

Track5Pulse1MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $4BA, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $4CA, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $4DA, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $4EA, $D  ; rom-asset .byte

Track5Pulse2MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $4F7, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $507, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $517, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $527, $9  ; rom-asset .byte

Track5TriangleMusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $530, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $540, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $550, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $560, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $570, $1  ; rom-asset .byte

SharedTrack6And7MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $571, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $581, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $591, $D  ; rom-asset .byte

Track7Pulse2MusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $59E, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $5AE, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $5BE, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $5CE, $D  ; rom-asset .byte

Track7TriangleMusicStream:
    .incbin "assets/generated/audio/music-mml.bin", $5DB, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $5EB, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $5FB, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $60B, $10  ; rom-asset .byte
    .incbin "assets/generated/audio/music-mml.bin", $61B, $B  ; rom-asset .byte
