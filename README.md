# Comodoro Rural 3D — protótipo 0.1

Projeto independente em Godot 4.3, inspirado na região de Comodoro (MT). Não é um mod instalável dentro do Farming Simulator 23 Mobile e não usa arquivos proprietários do FS23.

## O que existe nesta primeira base
- Terreno procedural de 400 x 400 m com ondulações simples.
- Estrada principal e acessos rurais de demonstração.
- Pequena sede de fazenda, galpão, silo e pasto.
- Árvores low-poly com colisão.
- Uma caminhonete provisória feita com primitivas 3D.
- Direção por WASD/setas e botões de toque na tela.
- Renderização Compatibility para priorizar aparelhos Android.

## Estado e limitações
Esta é uma base jogável inicial, não uma reprodução cartográfica fiel de Comodoro. O relevo ainda é procedural e não foi importado de um DEM; ruas e edifícios ainda não foram traçados a partir de dados oficiais. O veículo é um modelo provisório, sem marca ou logotipo licenciado. Ainda não há tráfego, agricultura funcional ou multiplayer.

## Abrir no computador
1. Instale Godot 4.3 Standard.
2. Importe o arquivo project.godot.
3. Execute a cena principal.

## APK Android
O repositório agora inclui `export_presets.cfg` e o workflow `.github/workflows/android-apk.yml`, que prepara Godot 4.3, templates de exportação, Java 17 e Android SDK e tenta gerar um APK de depuração.

Para iniciar manualmente: abra a aba **Actions** do GitHub, escolha **Build Android APK** e use **Run workflow**. Se concluir com sucesso, baixe o artefato `ComodoroRural-Android-debug` na execução. O APK ainda não foi gerado ou testado nesta conversa; a execução do workflow precisa confirmar o resultado.

## Próximas etapas
1. Validar a cena no Godot e corrigir erros.
2. Importar dados públicos de elevação e OpenStreetMap para uma área delimitada.
3. Substituir o veículo provisório por modelo 3D próprio/licenciado.
4. Configurar exportação Android e gerar APK de depuração.
