require_relative 'maquina-turing-universal'
require_relative 'maquinas-teste'

def executar_caso(nome, linker_code, fita_codificada, descricao_entrada)
  puts "\n" + "="*60
  puts " CASO DE TESTE: #{nome}"
  puts " Entrada original: #{descricao_entrada}"
  
  entrada_mtu = linker_code + "#" + fita_codificada
  puts " Entrada Codificada MTU (C(M)#w):"
  puts "   #{entrada_mtu[0..100]}..." if entrada_mtu.size > 100
  puts "   #{entrada_mtu}" if entrada_mtu.size <= 100
  puts "="*60
  
  mt = MTU.new
  decidiu = mt.processar(entrada_mtu)
  
  puts "\n RESULTADO:"
  puts "   Decidiu? #{decidiu ? 'SIM (Aceitou)' : 'NÃO (Rejeitou)'}"
  # Clean tape visualization: replace "_" or empty parts and show readable symbols
  clean_fita = mt.fita.reject { |x| x == "_" || x.nil? || x.empty? }
  puts "   Fita Resultante: #{mt.fita.inspect}"
  puts "   Fita Simplificada (sem vazios): #{clean_fita.inspect}"
  puts "   Cursor final na sub-máquina: #{mt.cursor}"
  puts "="*60
end

puts "=========================================================="
  puts "    SIMULADOR DE MÁQUINA DE TURING UNIVERSAL (MTU)       "
  puts "=========================================================="

# 1) LLC: a^n b^n
puts "\n>>> 1) Testes para a^n b^n"
executar_caso("LLC a^n b^n - Caso Válido 'aabb'", 
              MaquinasTeste.linker_an_bn, 
              MaquinasTeste.codificar_an_bn("aabb"), 
              "aabb (n=2)")

executar_caso("LLC a^n b^n - Caso Inválido 'abb'", 
              MaquinasTeste.linker_an_bn, 
              MaquinasTeste.codificar_an_bn("abb"), 
              "abb")

executar_caso("LLC a^n b^n - Caso Válido 'aaabbb'", 
              MaquinasTeste.linker_an_bn, 
              MaquinasTeste.codificar_an_bn("aaabbb"), 
              "aaabbb (n=3)")


# 2) LSC: a^n b^n c^n
puts "\n>>> 2) Testes para a^n b^n c^n"
executar_caso("LSC a^n b^n c^n - Caso Válido 'abc'", 
              MaquinasTeste.linker_an_bn_cn, 
              MaquinasTeste.codificar_an_bn_cn("abc"), 
              "abc (n=1)")

executar_caso("LSC a^n b^n c^n - Caso Válido 'aabbcc'", 
              MaquinasTeste.linker_an_bn_cn, 
              MaquinasTeste.codificar_an_bn_cn("aabbcc"), 
              "aabbcc (n=2)")

executar_caso("LSC a^n b^n c^n - Caso Inválido 'abbc'", 
              MaquinasTeste.linker_an_bn_cn, 
              MaquinasTeste.codificar_an_bn_cn("abbc"), 
              "abbc")


# 3) Multiplicação: a x b
puts "\n>>> 3) Testes para Multiplicação a x b"
executar_caso("Multiplicação 3 x 2 = 6", 
              MaquinasTeste.linker_multiplicacao, 
              MaquinasTeste.codificar_multiplicacao(3, 2), 
              "aaabb (3 x 2)")

executar_caso("Multiplicação 2 x 4 = 8", 
              MaquinasTeste.linker_multiplicacao, 
              MaquinasTeste.codificar_multiplicacao(2, 4), 
              "aabbbb (2 x 4)")