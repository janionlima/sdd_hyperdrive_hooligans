extends Node
## Barramento de eventos do jogo (autoload [code]Events[/code]).
##
## Contrato: specs/002-nave-pool-projeteis/contracts/eventos.md

## A nave sofreu dano e sobreviveu (RN-002-10).
@warning_ignore("unused_signal")
signal ship_invulnerability_started
## O tempo de invulnerabilidade se completou (RN-002-10).
@warning_ignore("unused_signal")
signal ship_invulnerability_ended
## O casco chegou a zero; uma vez por nave (RN-002-13).
@warning_ignore("unused_signal")
signal ship_destroyed
