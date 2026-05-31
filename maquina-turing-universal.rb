class MTU
  attr_accessor :fita, :estado, :cursor, :estado_leitura, :simbolo_leitura, :estado_destino, :simbolo_escrita, :movimento, :transicoes, :fita_cadeia

  def initialize
    @estado = :qi
    @cursor = 0
  end

  def processar(entrada)
    # The tape starts with '#' then 'entrada' then space padding
    @fita = "#" + entrada + " " * (entrada.size * 5 + 20)
    
    estado_leitura = ""
    simbolo_leitura = ""
    estado_destino = ""
    simbolo_escrita = ""
    movimento = nil
    transicoes = {}
    @fita_cadeia = []

    while true      
      simbolo_atual = @fita[@cursor]
      
      if simbolo_atual.nil?
        puts "Erro: Cursor saiu dos limites da fita."
        return false
      end

      case [@estado, simbolo_atual]

      # Start parsing: read initial '#'
      in [:qi, "#"]
        operar("#", :q_state_start, :R)

      # Start reading a state: expect 'q'
      in [:q_state_start, "q"]
        estado_leitura = "q"
        operar("q", :q_state_read, :R)

      # Reading non-accepting or accepting states (a's or b's)
      in [:q_state_read, "a"]
        estado_leitura << "a"
        operar("a", :q_state_read, :R)
      in [:q_state_read, "b"]
        estado_leitura << "b"
        operar("b", :q_state_read, :R)

      # State ends, symbol starts (starts with 't' or 'B')
      in [:q_state_read, "t"]
        simbolo_leitura = "t"
        operar("t", :q_symbol_read, :R)
      in [:q_state_read, "B"]
        simbolo_leitura = "B"
        operar("B", :q_symbol_done, :R)

      # Reading a symbol (starts with 't', followed by c's)
      in [:q_symbol_read, "c"]
        simbolo_leitura << "c"
        operar("c", :q_symbol_read, :R)

      # Symbol ends, next state starts (starts with 'q')
      in [:q_symbol_read, "q"]
        estado_destino = "q"
        operar("q", :q_dest_state_read, :R)
      in [:q_symbol_done, "q"]
        estado_destino = "q"
        operar("q", :q_dest_state_read, :R)

      # Reading destination state (starts with 'q', followed by a's or b's)
      in [:q_dest_state_read, "a"]
        estado_destino << "a"
        operar("a", :q_dest_state_read, :R)
      in [:q_dest_state_read, "b"]
        estado_destino << "b"
        operar("b", :q_dest_state_read, :R)

      # Destination state ends, destination symbol starts (starts with 't' or 'B')
      in [:q_dest_state_read, "t"]
        simbolo_escrita = "t"
        operar("t", :q_dest_symbol_read, :R)
      in [:q_dest_state_read, "B"]
        simbolo_escrita = "B"
        operar("B", :q_dest_symbol_done, :R)

      # Reading destination symbol (c's)
      in [:q_dest_symbol_read, "c"]
        simbolo_escrita << "c"
        operar("c", :q_dest_symbol_read, :R)

      # Destination symbol ends, movement starts (r or l)
      in [:q_dest_symbol_read, "r"]
        movimento = :R
        operar("r", :q_trans_done, :R)
      in [:q_dest_symbol_read, "l"]
        movimento = :L
        operar("l", :q_trans_done, :R)
      in [:q_dest_symbol_done, "r"]
        movimento = :R
        operar("r", :q_trans_done, :R)
      in [:q_dest_symbol_done, "l"]
        movimento = :L
        operar("l", :q_trans_done, :R)

      # Transition finished
      in [:q_trans_done, "q"]
        # Save the parsed transition
        transicoes[[estado_leitura, simbolo_leitura]] = [simbolo_escrita, estado_destino, movimento]
        
        # Reset and prepare to read the next state
        estado_leitura = "q"
        simbolo_leitura = ""
        estado_destino = ""
        simbolo_escrita = ""
        movimento = nil
        operar("q", :q_state_read, :R)

      in [:q_trans_done, "#"]
        # Save the last parsed transition
        transicoes[[estado_leitura, simbolo_leitura]] = [simbolo_escrita, estado_destino, movimento]
        
        # Reset and prepare to read the input tape w
        simbolo_leitura = ""
        operar("#", :q_tape_read, :R)

      # Reading the input tape w
      in [:q_tape_read, "t"]
        if simbolo_leitura != ""
          @fita_cadeia << simbolo_leitura
        end
        simbolo_leitura = "t"
        operar("t", :q_tape_read, :R)

      in [:q_tape_read, "c"]
        simbolo_leitura << "c"
        operar("c", :q_tape_read, :R)

      in [:q_tape_read, "B"]
        if simbolo_leitura != ""
          @fita_cadeia << simbolo_leitura
        end
        @fita_cadeia << "B"
        simbolo_leitura = ""
        operar("B", :q_tape_read, :R)

      in [:q_tape_read, " "]
        if simbolo_leitura != ""
          @fita_cadeia << simbolo_leitura
        end
        
        puts "Transições lidas:"
        transicoes.each do |k, v|
          puts "  (#{k[0]}, #{k[1]}) -> (#{v[0]}, #{v[1]}, #{v[2]})"
        end
        puts "Fita de entrada processada: #{@fita_cadeia.inspect}"
        puts "Iniciando a execução na sub-máquina..."
        puts "============================================="
        return submaquina(transicoes)

      else
        puts "Erro de sintaxe na fita da MTU: Estado atual: #{@estado}, Símbolo atual: '#{simbolo_atual}'"
        puts "Estado Leitura: '#{estado_leitura}', Símbolo Leitura: '#{simbolo_leitura}'"
        return false
      end
    end
  end

  def submaquina(transicoes)
    estado_mt = "qa"
    @cursor_leitura = 0

    while true
      if @cursor_leitura < 0
        @fita_cadeia.unshift("B")
        @cursor_leitura = 0
      elsif @cursor_leitura >= @fita_cadeia.size
        @fita_cadeia.push("B")
      end

      simbolo_leitura = @fita_cadeia[@cursor_leitura]
      leitura = [estado_mt, simbolo_leitura]

      puts "Sub-MT: Estado: #{estado_mt}, Lê: #{simbolo_leitura}"
      
      resultado = transicoes[leitura]
      if resultado.nil?
        puts "Sub-MT parada (sem transição definida)."
        aceita = estado_mt.start_with?("qb")
        puts "Estado de parada: #{estado_mt}. Aceita? #{aceita}"
        return aceita
      end

      simbolo_escrita, estado_destino, movimento = resultado
      puts "  -> Escreve: #{simbolo_escrita}, Próximo Estado: #{estado_destino}, Movimento: #{movimento}"

      @fita_cadeia[@cursor_leitura] = simbolo_escrita
      estado_mt = estado_destino

      if movimento == :R
        @cursor_leitura += 1
      else
        @cursor_leitura -= 1
      end
    end
  end

  def operar(escrever, estado, movimento = :R)
    @fita[@cursor] = escrever
    @estado = estado
    if movimento == :R
      @cursor += 1
    else
      @cursor -= 1
    end
  end

  def fita
    @fita_cadeia
  end

  def cursor
    @cursor_leitura
  end
end