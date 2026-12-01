# Configuração do Credo usada pelo pipeline de CI/CD.
#
# Só a checagem de Duplicated Code fica ligada: é o code smell que o
# pipeline detecta e transforma em issues no GitHub.
#
# Para rodar localmente: mix credo --strict
%{
  configs: [
    %{
      name: "default",
      files: %{
        included: ["lib/"],
        excluded: [~r"/_build/", ~r"/deps/"]
      },
      strict: true,
      color: true,
      checks: %{
        enabled: [
          # mass_threshold: tamanho mínimo (em nós da AST) de um trecho para
          # ele contar como duplicado. Quanto menor, mais trechos são pegos.
          {Credo.Check.Design.DuplicatedCode, [mass_threshold: 12, nodes_threshold: 2]}
        ]
      }
    }
  ]
}
