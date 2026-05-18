% =========================================================
% SISTEMA EXPERTO DE EVALUACION CREDITICIA
% =========================================================

:- initialization(main).

main :-
    iniciar_cuestionario.

% =========================================================
% FLUJO PRINCIPAL
% =========================================================

iniciar_cuestionario :-
    writeln('============================================='),
    writeln(' SISTEMA EXPERTO DE EVALUACION CREDITICIA '),
    writeln('============================================='),
    nl,

    % ======================
    % ETAPA 1 - IDENTIDAD
    % ======================

    pedir_nombre(Nombre),
    pedir_apellido(Apellido),
    pedir_edad(Edad),
    pedir_estado_civil(EstadoCivil),
    pedir_dependientes(TieneDependientes, CantDependientes),

    % =============================
    % ETAPA 2 - RELACION BANCO
    % =============================

    preguntar_tiene_cuenta(TieneCuenta),
    preguntar_datos_banco(TieneCuenta, AntiguedadCliente, HistorialInterno),

    % ==========================
    % ETAPA 3 - PERFIL LABORAL
    % ==========================

    pedir_ocupacion(Ocupacion),

    flujo_ocupacion(
        Ocupacion,
        TipoContrato,
        AntiguedadLaboral,
        SectorTrabajo,
        Empresa,
        EstabilidadIngresos
    ),

    % ==========================
    % ETAPA 4 - FINANZAS
    % ==========================

    pedir_ingresos(Ingresos),
    pedir_otros_ingresos(OtrosIngresos),
    pedir_gastos(Gastos),
    pedir_deudas(Deudas),
    preguntar_tarjeta_credito(TieneTarjeta, LimiteTarjeta, UsoTarjeta),
    preguntar_ahorros(TieneAhorros, Ahorros),

    % =============================
    % ETAPA 5 - HISTORIAL CREDITICIO
    % =============================

    preguntar_creditos_anteriores(
        TuvoCreditos,
        PagoPuntual,
        Mora,
        RechazadoAntes
    ),

    % ==========================
    % ETAPA 6 - VIVIENDA
    % ==========================

    preguntar_tipo_vivienda(TipoVivienda),
    preguntar_pago_vivienda(PagoVivienda),
    preguntar_tiempo_viviendo(TiempoViviendo),

    % ==========================
    % ETAPA 7 - SOLICITUD
    % ==========================

    preguntar_monto_solicitado(MontoSolicitado),
    preguntar_destino_credito(DestinoCredito),
    preguntar_plazo(Plazo),
    preguntar_aval(TieneAval),
    preguntar_bienes(Bienes),

    % ==========================
    % ETAPA 8 - EVALUACION
    % ==========================

    calcular_ingreso_total(Ingresos, OtrosIngresos, IngresoTotal),

    calcular_capacidad_pago(
        IngresoTotal,
        Gastos,
        Deudas,
        PagoVivienda,
        CapacidadPago
    ),

    calcular_ratio_endeudamiento(
        Deudas,
        IngresoTotal,
        Ratio
    ),

    calcular_puntaje_completo(
        Edad, EstadoCivil, TieneDependientes, CantDependientes,
        TieneCuenta, AntiguedadCliente, HistorialInterno,
        Ocupacion, TipoContrato, AntiguedadLaboral,
        SectorTrabajo, EstabilidadIngresos,
        IngresoTotal, TieneTarjeta, LimiteTarjeta, UsoTarjeta,
        TieneAhorros, Ahorros,
        TuvoCreditos, PagoPuntual, Mora, RechazadoAntes,
        TipoVivienda, TiempoViviendo,
        MontoSolicitado, DestinoCredito, Plazo, TieneAval, Bienes,
        Empresa,
        Ratio, Puntaje
    ),

    tomar_decision_completa(Puntaje, Ratio, Mora, Decision),

    % ==========================
    % ETAPA 9 - CONDICIONES FINANCIERAS
    % ==========================

    calcular_condiciones_financieras(
        Decision, Puntaje, Ratio, CapacidadPago,
        MontoSolicitado, Plazo,
        TasaAnual, PorcentajeAprobado, MontoAprobado,
        LineaAdicional, CuotaMensual, TotalPagar, TotalIntereses
    ),

    mostrar_resultado_detallado(
        Nombre, Apellido, Puntaje, Decision,
        CapacidadPago, Ratio, Mora,
        MontoSolicitado, MontoAprobado, PorcentajeAprobado,
        TasaAnual, Plazo, CuotaMensual, TotalPagar, TotalIntereses,
        LineaAdicional
    ).


% =========================================================
% ETAPA 1 - IDENTIDAD
% =========================================================

pedir_nombre(Nombre) :-
    write('1. Nombre: '),
    read_line_to_string(user_input, Nombre).

pedir_apellido(Apellido) :-
    write('2. Apellidos: '),
    read_line_to_string(user_input, Apellido).

pedir_edad(Edad) :-
    write('3. Edad: '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(Edad, Entrada),
        Edad >= 18
        -> true
        ;  writeln('Ingrese una edad valida (mayor a 18 años).'),
           pedir_edad(Edad)
    ).

pedir_estado_civil(EstadoCivil) :-
    writeln('4. Estado civil:'),
    writeln('A. Soltero'),
    writeln('B. Casado'),
    writeln('C. Divorciado'),
    writeln('D. Viudo'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> EstadoCivil = soltero ;
        Opcion = "B" -> EstadoCivil = casado ;
        Opcion = "C" -> EstadoCivil = divorciado ;
        Opcion = "D" -> EstadoCivil = viudo ;
        pedir_estado_civil(EstadoCivil)
    ).

pedir_dependientes(TieneDependientes, CantDependientes) :-
    writeln('5. ¿Tiene dependientes economicos?'),
    writeln('A. Si'),
    writeln('B. No'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" ->
            TieneDependientes = si,
            write('¿Cuantos?: '),
            read_line_to_string(user_input, Cant),
            number_string(CantDependientes, Cant),
            CantDependientes >= 0
        ;
        Opcion = "B" ->
            TieneDependientes = no,
            CantDependientes = 0
        ;
        pedir_dependientes(TieneDependientes, CantDependientes)
    ).


% =========================================================
% ETAPA 2 - RELACION BANCO
% =========================================================

preguntar_tiene_cuenta(TieneCuenta) :-
    writeln('6. ¿Tiene cuenta con nosotros?'),
    writeln('A. Si'),
    writeln('B. No'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> TieneCuenta = si ;
        Opcion = "B" -> TieneCuenta = no ;
        preguntar_tiene_cuenta(TieneCuenta)
    ).

preguntar_datos_banco(si, AntiguedadCliente, HistorialInterno) :-
    write('7. Años como cliente: '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(AntiguedadCliente, Entrada),
        AntiguedadCliente >= 0
        -> true
        ;  writeln('Ingrese un numero valido.'),
           preguntar_datos_banco(si, AntiguedadCliente, HistorialInterno)
    ),
    writeln('8. Historial con el banco:'),
    writeln('A. Excelente'),
    writeln('B. Bueno'),
    writeln('C. Regular'),
    writeln('D. Malo'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada2),
    string_upper(Entrada2, Opcion2),
    (
        Opcion2 = "A" -> HistorialInterno = excelente ;
        Opcion2 = "B" -> HistorialInterno = bueno ;
        Opcion2 = "C" -> HistorialInterno = regular ;
        Opcion2 = "D" -> HistorialInterno = malo ;
        writeln('Opcion invalida.'),
        preguntar_datos_banco(si, AntiguedadCliente, HistorialInterno)
    ).

preguntar_datos_banco(no, 0, ninguno).


% =========================================================
% ETAPA 3 - PERFIL LABORAL
% =========================================================

pedir_ocupacion(Ocupacion) :-
    writeln('9. Ocupacion:'),
    writeln('A. Empleado'),
    writeln('B. Independiente'),
    writeln('C. Estudiante'),
    writeln('D. Jubilado'),
    writeln('E. Desempleado'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> Ocupacion = empleado ;
        Opcion = "B" -> Ocupacion = independiente ;
        Opcion = "C" -> Ocupacion = estudiante ;
        Opcion = "D" -> Ocupacion = jubilado ;
        Opcion = "E" -> Ocupacion = desempleado ;
        pedir_ocupacion(Ocupacion)
    ).

flujo_ocupacion(
    empleado,
    TipoContrato,
    AntiguedadLaboral,
    SectorTrabajo,
    Empresa,
    EstabilidadIngresos
) :-
    preguntar_tipo_contrato(TipoContrato),
    preguntar_empresa(Empresa),
    preguntar_sector(SectorTrabajo),
    preguntar_antiguedad_laboral(AntiguedadLaboral),
    preguntar_estabilidad_ingresos(EstabilidadIngresos).

flujo_ocupacion(
    independiente,
    independiente,
    AntiguedadLaboral,
    negocio_propio,
    propio,
    EstabilidadIngresos
) :-
    preguntar_antiguedad_laboral(AntiguedadLaboral),
    preguntar_estabilidad_ingresos(EstabilidadIngresos).

flujo_ocupacion(estudiante,   no_aplica,   0, no_aplica, no_aplica, variable).
flujo_ocupacion(jubilado,     pension,     0, retiro,    no_aplica, estable).
flujo_ocupacion(desempleado,  desempleado, 0, no_aplica, no_aplica, inestable).

preguntar_tipo_contrato(TipoContrato) :-
    writeln('10. Tipo de contrato:'),
    writeln('A. Permanente'),
    writeln('B. Temporal'),
    writeln('C. Honorarios'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> TipoContrato = permanente ;
        Opcion = "B" -> TipoContrato = temporal ;
        Opcion = "C" -> TipoContrato = honorarios ;
        preguntar_tipo_contrato(TipoContrato)
    ).

preguntar_empresa(Empresa) :-
    write('11. Empresa: '),
    read_line_to_string(user_input, Empresa).

preguntar_sector(Sector) :-
    write('12. Sector laboral: '),
    read_line_to_string(user_input, Sector).

preguntar_antiguedad_laboral(Antiguedad) :-
    write('13. Antiguedad laboral en años: '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(Antiguedad, Entrada),
        Antiguedad >= 0
        -> true
        ;  writeln('Ingrese un numero valido.'),
           preguntar_antiguedad_laboral(Antiguedad)
    ).

preguntar_estabilidad_ingresos(Estabilidad) :-
    writeln('14. ¿Sus ingresos son estables?'),
    writeln('A. Si'),
    writeln('B. No'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> Estabilidad = estable ;
        Opcion = "B" -> Estabilidad = variable ;
        preguntar_estabilidad_ingresos(Estabilidad)
    ).


% =========================================================
% ETAPA 4 - FINANZAS
% =========================================================

pedir_ingresos(Ingresos) :-
    write('15. Ingresos mensuales: '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(Ingresos, Entrada),
        Ingresos >= 0
        -> true
        ;  writeln('Ingrese un numero valido.'),
           pedir_ingresos(Ingresos)
    ).

pedir_otros_ingresos(OtrosIngresos) :-
    write('16. Otros ingresos (0 si no tiene): '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(OtrosIngresos, Entrada),
        OtrosIngresos >= 0
        -> true
        ;  OtrosIngresos = 0
    ).

pedir_gastos(Gastos) :-
    write('17. Gastos mensuales: '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(Gastos, Entrada),
        Gastos >= 0
        -> true
        ;  writeln('Ingrese un numero valido.'),
           pedir_gastos(Gastos)
    ).

pedir_deudas(Deudas) :-
    write('18. Pago mensual de otras deudas (0 si no tiene): '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(Deudas, Entrada),
        Deudas >= 0
        -> true
        ;  Deudas = 0
    ).

preguntar_tarjeta_credito(TieneTarjeta, LimiteTarjeta, UsoTarjeta) :-
    writeln('19. ¿Tiene tarjeta de credito?'),
    writeln('A. Si'),
    writeln('B. No'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" ->
            TieneTarjeta = si,
            write('Limite de credito: '),
            read_line_to_string(user_input, Lim),
            number_string(LimiteTarjeta, Lim),
            LimiteTarjeta >= 0,
            write('Porcentaje de uso actual (0-100): '),
            read_line_to_string(user_input, Uso),
            number_string(UsoTarjeta, Uso),
            UsoTarjeta >= 0,
            UsoTarjeta =< 100
        ;
        Opcion = "B" ->
            TieneTarjeta = no,
            LimiteTarjeta = 0,
            UsoTarjeta = 0
        ;
        preguntar_tarjeta_credito(TieneTarjeta, LimiteTarjeta, UsoTarjeta)
    ).

preguntar_ahorros(TieneAhorros, Ahorros) :-
    writeln('20. ¿Tiene ahorros?'),
    writeln('A. Si'),
    writeln('B. No'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" ->
            TieneAhorros = si,
            write('Monto aproximado ahorrado: '),
            read_line_to_string(user_input, Ahorro),
            number_string(Ahorros, Ahorro),
            Ahorros >= 0
        ;
        Opcion = "B" ->
            TieneAhorros = no,
            Ahorros = 0
        ;
        preguntar_ahorros(TieneAhorros, Ahorros)
    ).


% =========================================================
% ETAPA 5 - HISTORIAL CREDITICIO
% =========================================================

preguntar_creditos_anteriores(
    TuvoCreditos,
    PagoPuntual,
    Mora,
    RechazadoAntes
) :-
    writeln('21. ¿Ha tenido creditos antes?'),
    writeln('A. Si'),
    writeln('B. No'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" ->
            TuvoCreditos = si,
            preguntar_pago_puntual(PagoPuntual),
            preguntar_mora(Mora),
            preguntar_rechazo_previo(RechazadoAntes)
        ;
        Opcion = "B" ->
            TuvoCreditos = no,
            PagoPuntual = no_aplica,
            Mora = ninguna,
            RechazadoAntes = no
        ;
        preguntar_creditos_anteriores(TuvoCreditos, PagoPuntual, Mora, RechazadoAntes)
    ).

preguntar_pago_puntual(PagoPuntual) :-
    writeln('22. ¿Pagaba puntualmente?'),
    writeln('A. Si'),
    writeln('B. No'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> PagoPuntual = si ;
        Opcion = "B" -> PagoPuntual = no ;
        preguntar_pago_puntual(PagoPuntual)
    ).

preguntar_mora(Mora) :-
    writeln('23. Nivel de mora:'),
    writeln('A. Ninguna'),
    writeln('B. Baja'),
    writeln('C. Alta'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> Mora = ninguna ;
        Opcion = "B" -> Mora = baja ;
        Opcion = "C" -> Mora = alta ;
        preguntar_mora(Mora)
    ).

preguntar_rechazo_previo(RechazadoAntes) :-
    writeln('24. ¿Le han rechazado creditos antes?'),
    writeln('A. Si'),
    writeln('B. No'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> RechazadoAntes = si ;
        Opcion = "B" -> RechazadoAntes = no ;
        preguntar_rechazo_previo(RechazadoAntes)
    ).


% =========================================================
% ETAPA 6 - VIVIENDA
% =========================================================

preguntar_tipo_vivienda(TipoVivienda) :-
    writeln('25. Tipo de vivienda:'),
    writeln('A. Propia'),
    writeln('B. Rentada'),
    writeln('C. Familiar'),
    writeln('D. Hipotecada'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> TipoVivienda = propia ;
        Opcion = "B" -> TipoVivienda = rentada ;
        Opcion = "C" -> TipoVivienda = familiar ;
        Opcion = "D" -> TipoVivienda = hipotecada ;
        preguntar_tipo_vivienda(TipoVivienda)
    ).

preguntar_pago_vivienda(PagoVivienda) :-
    write('26. Pago mensual de vivienda (0 si no aplica): '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(PagoVivienda, Entrada),
        PagoVivienda >= 0
        -> true
        ;  writeln('Ingrese un numero valido.'),
           preguntar_pago_vivienda(PagoVivienda)
    ).

preguntar_tiempo_viviendo(TiempoViviendo) :-
    write('27. Tiempo viviendo ahi (años): '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(TiempoViviendo, Entrada),
        TiempoViviendo >= 0
        -> true
        ;  writeln('Ingrese un numero valido.'),
           preguntar_tiempo_viviendo(TiempoViviendo)
    ).


% =========================================================
% ETAPA 7 - SOLICITUD
% =========================================================

preguntar_monto_solicitado(Monto) :-
    write('28. Monto solicitado: '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(Monto, Entrada),
        Monto >= 0
        -> true
        ;  writeln('Ingrese un numero valido.'),
           preguntar_monto_solicitado(Monto)
    ).

preguntar_destino_credito(Destino) :-
    writeln('29. Destino del credito:'),
    writeln('A. Vivienda'),
    writeln('B. Educacion'),
    writeln('C. Negocio'),
    writeln('D. Vehiculo'),
    writeln('E. Consolidacion de deudas'),
    writeln('F. Consumo'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> Destino = vivienda ;
        Opcion = "B" -> Destino = educacion ;
        Opcion = "C" -> Destino = negocio ;
        Opcion = "D" -> Destino = vehiculo ;
        Opcion = "E" -> Destino = deudas ;
        Opcion = "F" -> Destino = consumo ;
        preguntar_destino_credito(Destino)
    ).

preguntar_plazo(Plazo) :-
    write('30. Plazo en meses: '),
    read_line_to_string(user_input, Entrada),
    (
        number_string(Plazo, Entrada),
        Plazo > 0
        -> true
        ;  writeln('Ingrese un plazo valido (mayor a 0).'),
           preguntar_plazo(Plazo)
    ).

preguntar_aval(TieneAval) :-
    writeln('31. ¿Cuenta con aval?'),
    writeln('A. Si'),
    writeln('B. No'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> TieneAval = si ;
        Opcion = "B" -> TieneAval = no ;
        preguntar_aval(TieneAval)
    ).

preguntar_bienes(Bienes) :-
    writeln('32. Bienes a su nombre:'),
    writeln('A. Casa y auto'),
    writeln('B. Casa'),
    writeln('C. Auto'),
    writeln('D. Otros'),
    writeln('E. Ninguno'),
    write('Opcion: '),
    read_line_to_string(user_input, Entrada),
    string_upper(Entrada, Opcion),
    (
        Opcion = "A" -> Bienes = casa_y_auto ;
        Opcion = "B" -> Bienes = casa ;
        Opcion = "C" -> Bienes = auto ;
        Opcion = "D" -> Bienes = otros ;
        Opcion = "E" -> Bienes = ninguno ;
        preguntar_bienes(Bienes)
    ).


% =========================================================
% EVALUACIONES DE INGRESOS
% =========================================================

calcular_ingreso_total(Ingresos, OtrosIngresos, IngresoTotal) :-
    IngresoTotal is Ingresos + OtrosIngresos.

calcular_capacidad_pago(IngresoTotal, Gastos, Deudas, PagoVivienda, CapacidadPago) :-
    CapacidadPago is IngresoTotal - Gastos - Deudas - PagoVivienda.

calcular_ratio_endeudamiento(Deudas, IngresoTotal, Ratio) :-
    (
        IngresoTotal > 0
        -> Ratio is (Deudas / IngresoTotal) * 100
        ;  Ratio = 100
    ).


% =========================================================
% PUNTAJE COMPLETO
% =========================================================

calcular_puntaje_completo(
    Edad, EstadoCivil, TieneDependientes, CantDependientes,
    TieneCuenta, AntiguedadCliente, HistorialInterno,
    Ocupacion, TipoContrato, AntiguedadLaboral,
    SectorTrabajo, EstabilidadIngresos,
    IngresoTotal, TieneTarjeta, LimiteTarjeta, UsoTarjeta,
    TieneAhorros, Ahorros,
    TuvoCreditos, PagoPuntual, Mora, RechazadoAntes,
    TipoVivienda, TiempoViviendo,
    MontoSolicitado, DestinoCredito, Plazo, TieneAval, Bienes,
    Empresa,
    Ratio,
    PuntajeTotal
) :-

    % 1. EDAD (5-10 puntos)
    (Edad >= 25, Edad =< 55 -> PuntajeEdad = 10 ;
     Edad >= 21               -> PuntajeEdad = 7  ;
     Edad >= 18               -> PuntajeEdad = 5  ;
     PuntajeEdad = 0),

    % 2. ESTADO CIVIL (0-5 puntos)
    (EstadoCivil = casado     -> PuntajeEstadoCivil = 5 ;
     EstadoCivil = soltero    -> PuntajeEstadoCivil = 3 ;
     EstadoCivil = divorciado -> PuntajeEstadoCivil = 2 ;
     PuntajeEstadoCivil = 0),

    % 3. DEPENDIENTES (-5 a 3 puntos)
    (TieneDependientes = no  -> PuntajeDependientes = 3  ;
     CantDependientes =< 2   -> PuntajeDependientes = 1  ;
     CantDependientes =< 4   -> PuntajeDependientes = -2 ;
     PuntajeDependientes = -5),

    % 4. TIENE CUENTA + ANTIGÜEDAD (0-8 puntos)
    (TieneCuenta = si ->
        (AntiguedadCliente >= 5 -> PuntajeTieneCuenta = 8 ;
         AntiguedadCliente >= 2 -> PuntajeTieneCuenta = 5 ;
         PuntajeTieneCuenta = 3)
    ; PuntajeTieneCuenta = 0),

    % 5. HISTORIAL INTERNO (0-25 puntos)
    (HistorialInterno = excelente -> PuntajeHistorial = 25 ;
     HistorialInterno = bueno     -> PuntajeHistorial = 18 ;
     HistorialInterno = regular   -> PuntajeHistorial = 8  ;
     HistorialInterno = malo      -> PuntajeHistorial = 0  ;
     HistorialInterno = ninguno   -> PuntajeHistorial = 0  ;
     PuntajeHistorial = 0),

    % 6. OCUPACION (0-10 puntos)
    (Ocupacion = empleado      -> PuntajeOcupacion = 10 ;
     Ocupacion = independiente -> PuntajeOcupacion = 8  ;
     Ocupacion = jubilado      -> PuntajeOcupacion = 6  ;
     Ocupacion = estudiante    -> PuntajeOcupacion = 4  ;
     PuntajeOcupacion = 0),

    % 7. TIPO CONTRATO (0-12 puntos)
    (TipoContrato = permanente    -> PuntajeContrato = 12 ;
     TipoContrato = temporal      -> PuntajeContrato = 7  ;
     TipoContrato = honorarios    -> PuntajeContrato = 4  ;
     TipoContrato = independiente -> PuntajeContrato = 6  ;
     TipoContrato = pension       -> PuntajeContrato = 5  ;
     PuntajeContrato = 0),

    % 8. ANTIGÜEDAD LABORAL (0-10 puntos)
    (AntiguedadLaboral >= 5 -> PuntajeAntiguedad = 10 ;
     AntiguedadLaboral >= 2 -> PuntajeAntiguedad = 7  ;
     AntiguedadLaboral >= 1 -> PuntajeAntiguedad = 4  ;
     PuntajeAntiguedad = 2),

    % 9. SECTOR TRABAJO (0-5 puntos)
    (   atom(SectorTrabajo)
    ->  atom_string(SectorTrabajo, SectorStr)
    ;   SectorStr = SectorTrabajo
    ),
    string_lower(SectorStr, SectorLower),
    (SectorLower = "tecnologia" -> PuntajeSector = 5 ;
     SectorLower = "salud"      -> PuntajeSector = 5 ;
     SectorLower = "finanzas"   -> PuntajeSector = 5 ;
     SectorLower = "educacion"  -> PuntajeSector = 3 ;
     SectorLower = "gobierno"   -> PuntajeSector = 3 ;
     PuntajeSector = 0),

    % 10. ESTABILIDAD INGRESOS (0-8 puntos)
    (EstabilidadIngresos = estable  -> PuntajeEstabilidad = 8 ;
     EstabilidadIngresos = variable -> PuntajeEstabilidad = 3 ;
     PuntajeEstabilidad = 0),

    % 11. INGRESO TOTAL (2-20 puntos)
    (IngresoTotal >= 50000 -> PuntajeIngresos = 20 ;
     IngresoTotal >= 30000 -> PuntajeIngresos = 15 ;
     IngresoTotal >= 20000 -> PuntajeIngresos = 10 ;
     IngresoTotal >= 10000 -> PuntajeIngresos = 5  ;
     PuntajeIngresos = 2),

    % 12. USO TARJETA (-5 a 5 puntos)
    (TieneTarjeta = si, UsoTarjeta < 30  -> PuntajeUsoTarjeta = 5  ;
     TieneTarjeta = si, UsoTarjeta < 60  -> PuntajeUsoTarjeta = 2  ;
     TieneTarjeta = si, UsoTarjeta >= 80 -> PuntajeUsoTarjeta = -5 ;
     TieneTarjeta = si                   -> PuntajeUsoTarjeta = -2 ;
     PuntajeUsoTarjeta = 0),

    % 13. LIMITE TARJETA (0-5 puntos)
    (LimiteTarjeta >= 100000 -> PuntajeLimite = 5 ;
     LimiteTarjeta >= 50000  -> PuntajeLimite = 3 ;
     LimiteTarjeta >= 20000  -> PuntajeLimite = 2 ;
     LimiteTarjeta > 0       -> PuntajeLimite = 1 ;
     PuntajeLimite = 0),

    % 14. AHORROS (0-10 puntos)
    (Ahorros >= IngresoTotal * 6 -> PuntajeAhorros = 10 ;
     Ahorros >= IngresoTotal * 3 -> PuntajeAhorros = 7  ;
     Ahorros >= IngresoTotal     -> PuntajeAhorros = 4  ;
     Ahorros > 0                 -> PuntajeAhorros = 2  ;
     PuntajeAhorros = 0),

    % 15. BONIFICACION TENER AHORROS (0-2 puntos)
    (TieneAhorros = si -> PuntajeTieneAhorros = 2 ; PuntajeTieneAhorros = 0),

    % 16. HISTORIAL CREDITICIO PREVIO (0-20 puntos)
    (TuvoCreditos = no                                     -> PuntajeCreditosPrevios = 5  ;
     TuvoCreditos = si, PagoPuntual = si, Mora = ninguna   -> PuntajeCreditosPrevios = 20 ;
     TuvoCreditos = si, PagoPuntual = si, Mora = baja      -> PuntajeCreditosPrevios = 12 ;
     TuvoCreditos = si, PagoPuntual = no                   -> PuntajeCreditosPrevios = 0  ;
     PuntajeCreditosPrevios = 0),

    % 17. RECHAZOS PREVIOS (0 o -10 puntos)
    (RechazadoAntes = si -> PuntajeRechazos = -10 ; PuntajeRechazos = 0),

    % 18. MORA (0 a -20 puntos)
    (Mora = ninguna -> PuntajeMora = 0   ;
     Mora = baja    -> PuntajeMora = -10 ;
     PuntajeMora = -20),

    % 19. TIPO VIVIENDA (1-8 puntos)
    (TipoVivienda = propia     -> PuntajeVivienda = 8 ;
     TipoVivienda = hipotecada -> PuntajeVivienda = 5 ;
     TipoVivienda = familiar   -> PuntajeVivienda = 3 ;
     PuntajeVivienda = 1),

    % 20. TIEMPO EN VIVIENDA (0-5 puntos)
    (TiempoViviendo >= 5 -> PuntajeTiempoVivienda = 5 ;
     TiempoViviendo >= 2 -> PuntajeTiempoVivienda = 3 ;
     TiempoViviendo >= 1 -> PuntajeTiempoVivienda = 1 ;
     PuntajeTiempoVivienda = 0),

    % 21. RATIO ENDEUDAMIENTO (0-15 puntos)
    (Ratio < 30 -> PuntajeRatio = 15 ;
     Ratio < 45 -> PuntajeRatio = 10 ;
     Ratio < 60 -> PuntajeRatio = 5  ;
     PuntajeRatio = 0),

    % 22. EMPRESA (0-5 puntos)
    (   atom(Empresa)
    ->  atom_string(Empresa, EmpresaStr)
    ;   EmpresaStr = Empresa
    ),
    string_lower(EmpresaStr, EmpresaLower),
    (sub_string(EmpresaLower, _, _, _, "multinacional") -> PuntajeEmpresa = 5 ;
     sub_string(EmpresaLower, _, _, _, "gobierno")      -> PuntajeEmpresa = 4 ;
     sub_string(EmpresaLower, _, _, _, "startup")       -> PuntajeEmpresa = 2 ;
     EmpresaLower \= "", EmpresaLower \= "no_aplica"    -> PuntajeEmpresa = 1 ;
     PuntajeEmpresa = 0),

    % 23. DESTINO DEL CREDITO (-5 a 10 puntos)
    (DestinoCredito = vivienda  -> PuntajeDestino = 10 ;
     DestinoCredito = educacion -> PuntajeDestino = 8  ;
     DestinoCredito = negocio   -> PuntajeDestino = 5  ;
     DestinoCredito = vehiculo  -> PuntajeDestino = 3  ;
     DestinoCredito = deudas    -> PuntajeDestino = -5 ;
     DestinoCredito = consumo   -> PuntajeDestino = 0  ;
     PuntajeDestino = 0),

    % 24. RELACION MONTO/INGRESO (0-10 puntos)
    (IngresoTotal > 0, Plazo > 0 ->
        RelacionMontoIngreso is MontoSolicitado / (IngresoTotal * Plazo)
    ;   RelacionMontoIngreso = 1),
    (RelacionMontoIngreso < 0.3 -> PuntajeMonto = 10 ;
     RelacionMontoIngreso < 0.5 -> PuntajeMonto = 5  ;
     RelacionMontoIngreso < 0.7 -> PuntajeMonto = 0  ;
     PuntajeMonto = -5),

    % 25. PLAZO (0-5 puntos)
    (Plazo =< 24 -> PuntajePlazo = 5 ;
     Plazo =< 48 -> PuntajePlazo = 3 ;
     Plazo =< 72 -> PuntajePlazo = 1 ;
     PuntajePlazo = 0),

    % 26. AVAL (0-10 puntos)
    (TieneAval = si -> PuntajeAval = 10 ; PuntajeAval = 0),

    % 27. BIENES (0-8 puntos)
    (Bienes = casa_y_auto -> PuntajeBienes = 8 ;
     Bienes = casa        -> PuntajeBienes = 5 ;
     Bienes = auto        -> PuntajeBienes = 3 ;
     Bienes = otros       -> PuntajeBienes = 2 ;
     PuntajeBienes = 0),

    % TOTAL
    PuntajeTotal is
        PuntajeEdad          +
        PuntajeEstadoCivil   +
        PuntajeDependientes  +
        PuntajeTieneCuenta   +
        PuntajeHistorial     +
        PuntajeOcupacion     +
        PuntajeContrato      +
        PuntajeAntiguedad    +
        PuntajeSector        +
        PuntajeEstabilidad   +
        PuntajeIngresos      +
        PuntajeUsoTarjeta    +
        PuntajeLimite        +
        PuntajeAhorros       +
        PuntajeTieneAhorros  +
        PuntajeCreditosPrevios +
        PuntajeRechazos      +
        PuntajeMora          +
        PuntajeVivienda      +
        PuntajeTiempoVivienda +
        PuntajeRatio         +
        PuntajeEmpresa       +
        PuntajeDestino       +
        PuntajeMonto         +
        PuntajePlazo         +
        PuntajeAval          +
        PuntajeBienes.


% =========================================================
% DECISION
% =========================================================

tomar_decision_completa(Puntaje, Ratio, Mora, Decision) :-
    (Mora = alta, Ratio > 60 -> Decision = rechazado_riesgo_alto ;
     Puntaje >= 150           -> Decision = aprobado_premium      ;
     Puntaje >= 110           -> Decision = aprobado              ;
     Puntaje >= 80            -> Decision = aprobado_condicionado ;
     Puntaje >= 50            -> Decision = en_revision           ;
     Decision = rechazado).


% =========================================================
% CONDICIONES FINANCIERAS
% =========================================================

% calcular_condiciones_financieras(
%   +Decision, +Puntaje, +Ratio, +CapacidadPago,
%   +MontoSolicitado, +Plazo,
%   -TasaAnual, -PorcentajeAprobado, -MontoAprobado,
%   -LineaAdicional, -CuotaMensual, -TotalPagar, -TotalIntereses
% )

calcular_condiciones_financieras(
    Decision, Puntaje, Ratio, CapacidadPago,
    MontoSolicitado, Plazo,
    TasaAnual, PorcentajeAprobado, MontoAprobado,
    LineaAdicional, CuotaMensual, TotalPagar, TotalIntereses
) :-

    % --- 1. Tasa anual segun decision ---
    (Decision = aprobado_premium      -> TasaAnual = 8.0  ;
     Decision = aprobado              -> TasaAnual = 12.0 ;
     Decision = aprobado_condicionado -> TasaAnual = 18.0 ;
     TasaAnual = 0.0),

    % --- 2. Porcentaje aprobable ---
    % Se combinan tres factores: capacidad de pago, ratio y puntaje.
    % Factor A: ¿la capacidad de pago cubre al menos la cuota estimada?
    %   Estimamos cuota simple = MontoSolicitado / Plazo (sin intereses, como piso)
    (Plazo > 0 -> CuotaEstimadaBase is MontoSolicitado / Plazo ; CuotaEstimadaBase = 0),
    (CapacidadPago >= CuotaEstimadaBase -> FactorCapacidad = 40 ; FactorCapacidad = 20),

    % Factor B: ratio de endeudamiento
    (Ratio < 30 -> FactorRatio = 30 ;
     Ratio < 45 -> FactorRatio = 20 ;
     Ratio < 60 -> FactorRatio = 10 ;
     FactorRatio = 0),

    % Factor C: puntaje crediticio
    (Puntaje >= 150 -> FactorPuntaje = 30 ;
     Puntaje >= 110 -> FactorPuntaje = 20 ;
     Puntaje >= 80  -> FactorPuntaje = 10 ;
     FactorPuntaje = 0),

    % Sumar factores y redondear al 10% mas cercano (maximo 100%)
    SumaFactores is FactorCapacidad + FactorRatio + FactorPuntaje,
    PorcentajeSinRedondear is min(SumaFactores, 100),
    PorcentajeAprobado is round(PorcentajeSinRedondear / 10) * 10,

    % --- 3. Monto aprobado ---
    MontoAprobado is MontoSolicitado * PorcentajeAprobado / 100,

    % --- 4. Linea adicional para Premium ---
    % El excedente sobre 150 puntos da hasta 50% de linea extra (maximo 230-150=80 pts extra)
    (Decision = aprobado_premium ->
        ExcedentePuntos is Puntaje - 150,
        LineaAdicional is MontoAprobado * ExcedentePuntos / 80
    ;
        LineaAdicional = 0
    ),

    % --- 5. Cuota mensual con interes compuesto ---
    %   Formula: C = P * [r(1+r)^n] / [(1+r)^n - 1]
    %   donde r = tasa mensual = TasaAnual / 12 / 100
    %         n = numero de meses (Plazo)
    %         P = MontoAprobado
    (MontoAprobado > 0, Plazo > 0, TasaAnual > 0 ->
        TasaMensual is TasaAnual / 12.0 / 100.0,
        Factor is (1 + TasaMensual) ** Plazo,
        CuotaMensual is MontoAprobado * (TasaMensual * Factor) / (Factor - 1)
    ;
    MontoAprobado > 0, Plazo > 0 ->
        CuotaMensual is MontoAprobado / Plazo
    ;
        CuotaMensual = 0
    ),

    % --- 6. Total a pagar e intereses ---
    TotalPagar    is CuotaMensual * Plazo,
    TotalIntereses is TotalPagar - MontoAprobado.


% =========================================================
% RESULTADO FINAL
% =========================================================

mostrar_resultado_detallado(
    Nombre, Apellido, Puntaje, Decision,
    CapacidadPago, Ratio, Mora,
    MontoSolicitado, MontoAprobado, PorcentajeAprobado,
    TasaAnual, Plazo, CuotaMensual, TotalPagar, TotalIntereses,
    LineaAdicional
) :-
    nl,
    writeln('============================================='),
    writeln('             RESULTADO FINAL                '),
    writeln('============================================='),
    format('Cliente            : ~w ~w~n',    [Nombre, Apellido]),
    format('Puntaje total      : ~w / 230~n', [Puntaje]),
    format('Capacidad de pago  : $~2f mensuales~n', [CapacidadPago]),
    format('Ratio endeudamiento: ~2f%%~n',    [Ratio]),
    format('Nivel de mora      : ~w~n',       [Mora]),
    write('Decision           : '),
    (Decision = aprobado_premium      -> writeln('APROBADO (Premium)')     ;
     Decision = aprobado              -> writeln('APROBADO')               ;
     Decision = aprobado_condicionado -> writeln('APROBADO CONDICIONADO')  ;
     Decision = en_revision           -> writeln('EN REVISION')            ;
     Decision = rechazado             -> writeln('RECHAZADO')              ;
     Decision = rechazado_riesgo_alto -> writeln('RECHAZADO (Alto Riesgo)')),

    % ---- CONDICIONES FINANCIERAS (solo si hay aprobacion) ----
    (   (Decision = aprobado_premium ;
         Decision = aprobado ;
         Decision = aprobado_condicionado)
    ->
        nl,
        writeln('---------------------------------------------'),
        writeln('        CONDICIONES DEL CREDITO             '),
        writeln('---------------------------------------------'),
        format('Monto solicitado   : $~2f~n', [MontoSolicitado]),
        format('Porcentaje aprobado: ~w%%~n',  [PorcentajeAprobado]),
        format('Monto aprobado     : $~2f~n', [MontoAprobado]),
        nl,
        format('Tasa anual (TIA)   : ~1f%%~n', [TasaAnual]),
        TasaMensualMostrar is TasaAnual / 12.0,
        format('Tasa mensual       : ~4f%%~n', [TasaMensualMostrar]),
        format('Plazo              : ~w meses~n', [Plazo]),
        nl,
        writeln('  +---------------------------------------+'),
        format('  |  PAGO MENSUAL  :  $~12|~2f  |~n', [CuotaMensual]),
        writeln('  +---------------------------------------+'),
        format('  |  TOTAL INTERES :  $~12|~2f  |~n', [TotalIntereses]),
        writeln('  +---------------------------------------+'),
        nl,
        format('Total a pagar      : $~2f~n', [TotalPagar]),
        format('  (capital $~2f  +  intereses $~2f)~n', [MontoAprobado, TotalIntereses]),

        % Linea adicional solo para Premium
        (Decision = aprobado_premium, LineaAdicional > 0 ->
            nl,
            writeln('---------------------------------------------'),
            writeln('   BENEFICIO PREMIUM: LINEA ADICIONAL       '),
            writeln('---------------------------------------------'),
            format('Linea adicional    : $~2f~n', [LineaAdicional]),
            LineaTotal is MontoAprobado + LineaAdicional,
            format('Linea total maxima : $~2f~n', [LineaTotal])
        ; true)
    ;
        true
    ),

    writeln('============================================='),

    % ---- MENSAJES POR DECISION ----

    (Decision = aprobado_premium ->
        nl,
        writeln('FELICIDADES - Eres cliente Premium.'),
        writeln('Beneficios especiales:'),
        writeln('  - Mejor tasa de interes (8% anual)'),
        writeln('  - Sin comisiones por apertura'),
        writeln('  - Linea de credito adicional proporcional a su puntaje')
    ; true),

    (Decision = aprobado_condicionado ->
        nl,
        writeln('RECOMENDACIONES:'),
        writeln('  - Mejorar historial crediticio'),
        writeln('  - Reducir deudas existentes'),
        writeln('  - Considerar un aval para mejores condiciones')
    ; true),

    (Decision = en_revision ->
        nl,
        writeln('DOCUMENTACION REQUERIDA:'),
        writeln('  - Comprobantes de ingresos (ultimos 3 meses)'),
        writeln('  - Estado de cuenta bancario (ultimos 6 meses)'),
        writeln('  - Identificacion oficial')
    ; true),

    (Decision = rechazado ->
        nl,
        writeln('MOTIVOS DEL RECHAZO:'),
        writeln('  - Puntaje crediticio insuficiente'),
        (Ratio >= 60 -> writeln('  - Alto nivel de endeudamiento') ; true),
        (Mora = alta -> writeln('  - Historial de mora significativo') ; true),
        nl,
        writeln('SUGERENCIAS:'),
        writeln('  - Mejorar su historial crediticio por 6 meses'),
        writeln('  - Reducir sus deudas actuales'),
        writeln('  - Vuelva a solicitar en 3 meses')
    ; true),

    (Decision = rechazado_riesgo_alto ->
        nl,
        writeln('RIESGO CREDITICIO EXTREMO'),
        writeln('Se recomienda:'),
        writeln('  - Programa de rehabilitacion crediticia'),
        writeln('  - Consolidacion de deudas'),
        writeln('  - Asesoria financiera')
    ; true),

    nl.