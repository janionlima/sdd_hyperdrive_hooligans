# Contrato: sinais e comandos

## Barramento de eventos (`Events`, autoload em `src/systems/`)

| Sinal | Quando | Regra |
| --- | --- | --- |
| `ship_invulnerability_started()` | a nave sofreu dano e sobreviveu | RN-002-10 |
| `ship_invulnerability_ended()` | o tempo se completou | RN-002-10 |
| `ship_destroyed()` | o casco chegou a zero; uma vez por nave | RN-002-13 |

A spec 003 em diante pode acrescentar sinais; mudar estes exige revisar esta lista.

O `ProjectileSystem` tem um sinal próprio, `updated()`, emitido uma vez por passo. A apresentação copia as
posições nesse momento. Ele fica fora do barramento por interessar só ao desenho.

O `DebugDamage` tem o sinal próprio `hull_reported(current, maximum)`, emitido a cada acionamento
(RN-002-27). A apresentação mostra o valor na tela; o comando só o escreve no log.

## Ações de entrada (`project.godot`)

| Ações | Origem |
| --- | --- |
| `key_left`, `key_right`, `key_up`, `key_down` | setas e WASD, pela posição física da tecla |
| `dpad_left`, `dpad_right`, `dpad_up`, `dpad_down` | direcional digital |
| `stick_left`, `stick_right`, `stick_up`, `stick_down` | analógico esquerdo, com zona neutra |
| `debug_damage` | Tecla K, só em versão de desenvolvimento (RN-002-27, 28) |
