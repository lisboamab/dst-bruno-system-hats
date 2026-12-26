name = "Morreu, mas Passa Bem (Bruno System Hats)"
version = "1.1.0"
author = "lisboamab"

-- Sem acentos para o Mod Uploader, que os estraga. No jogo ("locale" existe) vale a versao de baixo.
description = [[
Coloque chapeus, capacetes e qualquer item de cabeca nos esqueletos, so de enfeite.

- O item nao gasta, nao estraga e volta para voce quando quiser
- O chapeu de minerador ilumina sem consumir carga

Clique no esqueleto com o chapeu na mao para colocar. Botao direito para tirar.
]]

if locale ~= nil then
    description = [[
Coloque chapéus, capacetes e qualquer item de cabeça nos esqueletos, só de enfeite.

- O item não gasta, não estraga e volta para você quando quiser
- O chapéu de minerador ilumina sem consumir carga

Clique no esqueleto com o chapéu na mão para colocar. Botão direito para tirar.
]]
end

forumthread = ""
api_version = 10

dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false

client_only_mod = false
all_clients_require_mod = true

icon_atlas = "modicon.xml"
icon = "modicon.tex"

server_filter_tags = { "bruno system hats", "decoration" }
