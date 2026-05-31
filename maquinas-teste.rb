module MaquinasTeste
  module_function

  # Helper to translate from reference encoding (fa, fb, sc, _, d, e) 
  # to the new requested notation (qa, qb, tc, B, r, l)
  def traduzir(cadeia)
    cadeia.tr("fs_de", "qtBrl")
  end

  # 1) MT que reconhece uma Linguagem Livre de Contexto a^n b^n
  def linker_an_bn
    traduzir(
      "fascfaascccd" + 
      "fasccccfaaasccccd" + 
      "fa_fb_d" + 
      "faascfaascd" + 
      "faasccccfaasccccd" + 
      "faasccfaaaascccce" + 
      "faaaascfaaaasce" + 
      "faaaasccccfaaaascccce" + 
      "faaaascccfascccd" + 
      "faaasccccfaaasccccd" + 
      "faaa_fb_d"
    )
  end

  def codificar_an_bn(string)
    return "B" if string.nil? || string.empty?
    string.chars.map do |c|
      case c
      when 'a' then 'tc'
      when 'b' then 'tcc'
      else raise "Símbolo inválido para anbn: #{c}"
      end
    end.join
  end

  # 2) MT que reconhece uma Linguagem Sensível ao Contexto a^n b^n c^n
  def linker_an_bn_cn
    traduzir(
      "fascfaasccccd" + 
      "fascccccfaaaaascccccd" + 
      "fa_fb_d" + 
      "faascfaascd" + 
      "faascccccfaascccccd" + 
      "faasccfaaascccccd" + 
      "faaasccfaaasccd" + 
      "faaasccccccfaaasccccccd" + 
      "faaascccfaaaasccccccce" + 
      "faaaasccfaaaascce" + 
      "faaaascfaaaasce" + 
      "faaaascccccfaaaascccccce" + 
      "faaaasccccccfaaaasccccccce" + 
      "faaaasccccfasccccd" + 
      "faaaaascccccfaaaaascccccd" + 
      "faaaaasccccccfaaaaasccccccd" + 
      "faaaaa_fb_d"
    )
  end

  def codificar_an_bn_cn(string)
    return "B" if string.nil? || string.empty?
    string.chars.map do |c|
      case c
      when 'a' then 'tc'
      when 'b' then 'tcc'
      when 'c' then 'tccc'
      else raise "Símbolo inválido para anbncn: #{c}"
      end
    end.join
  end

  # 3) MT que faz multiplicações a x b
  def linker_multiplicacao
    traduzir(
      "fascfaasccccd" +
      "fasccfaaaaaaascce" +
      "faascfaascd" +
      "faascccccfaascccccd" +
      "faasccfaaascccccd" +
      "faaasccfaaasccd" +
      "faaascccfaaascccd" +
      "faaa_faaaasccce" +
      "faaaascccfaaaasccce" +
      "faaaasccfaaaascce" +
      "faaaascccccfaaaaascccccd" +
      "faaaaasccfaaascccccd" +
      "faaaaascccfaaaaaasccce" +
      "faaaaa_faaaaaa_e" +
      "faaaaaascccccfaaaaaascce" +
      "faaaaaasccfaaaaaascce" +
      "faaaaaascfaaaaaasce" +
      "faaaaaasccccfasccccd" +
      "faaaaaaasccccfaaaaaaaa_e" +
      "faaaaaaaasccccfaaaaaaaa_e" +
      "faaaaaaaa_faaaaaaaaa_d" +
      "faaaaaaaaa_faaaaaaaaa_d" +
      "faaaaaaaaasccfaaaaaaaaa_d" +
      "faaaaaaaaascccfbscccd"
    )
  end

  def codificar_multiplicacao(a, b)
    return "B" if a == 0 && b == 0
    ("tc" * a) + ("tcc" * b)
  end
end
