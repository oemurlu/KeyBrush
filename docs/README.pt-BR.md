<p align="center">
  <img src="../.github/assets/icon.png" width="128" height="128" alt="KeyBrush">
</p>

<h1 align="center">KeyBrush</h1>

<p align="center">Bloqueie o teclado, o mouse e o trackpad do seu Mac enquanto você os limpa.</p>

<p align="center"><a href="../README.md">English</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <b>Português (Brasil)</b></p>

<p align="center"><img src="../.github/assets/demo.gif" width="720" alt="Tela de bloqueio do KeyBrush em um MacBook"></p>

## O que ele faz

- Bloqueia o teclado (incluindo atalhos, teclas de mídia e teclas F), o mouse e o trackpad, e a Touch Bar nos Macs que têm uma.
- Mostra uma tela de bloqueio: azul translúcido ou totalmente preta para ver bem a poeira.
- Desbloqueia sozinho após 15 segundos a 5 minutos. Um bloqueio sempre termina sozinho.
- Desbloquear antes: mantenha pressionado o botão do mouse, ou ⌘ esquerdo + ⌘ direito, por 3 segundos. O Touch ID é opcional.
- Fica na barra de menus e em uma janela pequena. Pode abrir ao iniciar sessão e começar a limpeza na hora.
- Disponível em inglês, turco, alemão, espanhol, francês e português (Brasil).

## Requisitos

- macOS 15.6 ou posterior, Mac com Apple Silicon.
- Uma permissão: **Acessibilidade** (macOS 15.6–26) ou **Controle do Dispositivo e Acesso a Dados** (macOS 27). A primeira abertura guia você.

## Instalação

Baixe a versão mais recente em **[oemurlu.dev/keybrush](https://oemurlu.dev/keybrush/)**, abra o DMG e arraste o KeyBrush para Aplicativos. Ele é assinado e notarizado pela Apple. Novas versões chegam pelo próprio app.

Para compilar você mesmo, abra `KeyBrush.xcodeproj` no Xcode e execute o esquema **KeyBrush**.

## Privacidade

O KeyBrush usa sua permissão apenas para bloquear teclas e cliques durante a limpeza. Ele não lê o que você digita nem coleta dados. Sua única solicitação de rede é uma verificação de atualizações, uma vez por dia. Ela nunca acontece durante um bloqueio, não envia informações sobre o seu Mac e pode ser desativada nos Ajustes.

## Licença

MIT — veja [LICENSE](../LICENSE). Feito por [@oemurlu](https://github.com/oemurlu).
