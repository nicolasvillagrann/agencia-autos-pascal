
program AgenciaAutos;

const
  ANIO_INI = 2015;
  ANIO_FIN = 2026;
  FIN = 'MMM';

type
  cadena = string[20];
  rangoAnio = ANIO_INI..ANIO_FIN;

  auto = record
    patente: cadena;
    anio: rangoAnio;
    marca: cadena;
    color: cadena;
    modelo: cadena;
  end;

  lista = ^nodoLista;
  nodoLista = record
    dato: auto;
    sig: lista;
  end;

  { i) ABB ordenado por patente }
  arbolPatente = ^nodoPatente;
  nodoPatente = record
    dato: auto;
    HI, HD: arbolPatente;
  end;

  { ii) ABB ordenado por marca; cada nodo tiene la lista de autos }
  arbolMarca = ^nodoMarca;
  nodoMarca = record
    marca: cadena;
    autos: lista;
    HI, HD: arbolMarca;
  end;

  vectorAnios = array[rangoAnio] of lista;

procedure agregarAdelante(var L: lista; a: auto);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato := a;
  nuevo^.sig := L;
  L := nuevo;
end;

{ ---------- a) Generación ---------- }

procedure generarAuto(var a: auto);
const
  marcas: array[1..5] of cadena = ('FIAT', 'FORD', 'TOYOTA', 'RENAULT', 'PEUGEOT');
  modelos: array[1..5, 1..3] of cadena = (
    ('Cronos', 'Argo', 'Pulse'),
    ('Ka', 'Focus', 'Ranger'),
    ('Etios', 'Corolla', 'Hilux'),
    ('Kwid', 'Sandero', 'Duster'),
    ('208', '308', '2008'));
  colores: array[1..5] of cadena = ('Blanco', 'Negro', 'Gris', 'Rojo', 'Azul');

  function letra: char;
  begin
    letra := chr(ord('A') + random(26));
  end;

  function digito: char;
  begin
    digito := chr(ord('0') + random(10));
  end;

var
  m: integer;
begin
  { Aproximadamente 1 de cada 30 veces se genera la marca de corte }
  if (random(30) = 0) then
    a.marca := FIN
  else begin
    m := random(5) + 1;
    a.marca := marcas[m];
    a.modelo := modelos[m, random(3) + 1];
    a.color := colores[random(5) + 1];
    a.anio := ANIO_INI + random(ANIO_FIN - ANIO_INI + 1);
    { Formato AA123BB }
    a.patente := '';
    a.patente := a.patente + letra;
    a.patente := a.patente + letra;
    a.patente := a.patente + digito;
    a.patente := a.patente + digito;
    a.patente := a.patente + digito;
    a.patente := a.patente + letra;
    a.patente := a.patente + letra;
  end;
end;

procedure insertarPorPatente(var A: arbolPatente; x: auto; var inserto: boolean);
begin
  if (A = nil) then begin
    new(A);
    A^.dato := x;
    A^.HI := nil;
    A^.HD := nil;
    inserto := true;
  end
  else if (x.patente < A^.dato.patente) then
    insertarPorPatente(A^.HI, x, inserto)
  else if (x.patente > A^.dato.patente) then
    insertarPorPatente(A^.HD, x, inserto)
  else
    inserto := false; { patente repetida }
end;

procedure insertarPorMarca(var A: arbolMarca; x: auto);
begin
  if (A = nil) then begin
    new(A);
    A^.marca := x.marca;
    A^.autos := nil;
    A^.HI := nil;
    A^.HD := nil;
    agregarAdelante(A^.autos, x);
  end
  else if (x.marca < A^.marca) then
    insertarPorMarca(A^.HI, x)
  else if (x.marca > A^.marca) then
    insertarPorMarca(A^.HD, x)
  else
    agregarAdelante(A^.autos, x);
end;

procedure generarEstructuras(var AP: arbolPatente; var AM: arbolMarca);
var
  a: auto;
  inserto: boolean;
begin
  AP := nil;
  AM := nil;
  generarAuto(a);
  while (a.marca <> FIN) do begin
    insertarPorPatente(AP, a, inserto);
    if (inserto) then begin
      insertarPorMarca(AM, a);
      writeln(a.patente, '  ', a.anio, '  ', a.marca, '  ', a.modelo, '  ', a.color);
    end;
    generarAuto(a);
  end;
end;

{ ---------- b) Cantidad por marca (árbol por patente) ---------- }

{ Hay que recorrer todo el árbol, porque no está ordenado por marca }
function contarEnPatentes(A: arbolPatente; marca: cadena): integer;
var
  actual: integer;
begin
  if (A = nil) then
    contarEnPatentes := 0
  else begin
    if (A^.dato.marca = marca) then actual := 1
    else actual := 0;
    contarEnPatentes := actual + contarEnPatentes(A^.HI, marca)
                               + contarEnPatentes(A^.HD, marca);
  end;
end;

{ ---------- c) Cantidad por marca (árbol por marca) ---------- }

function contarLista(L: lista): integer;
var
  cant: integer;
begin
  cant := 0;
  while (L <> nil) do begin
    cant := cant + 1;
    L := L^.sig;
  end;
  contarLista := cant;
end;

function contarEnMarcas(A: arbolMarca; marca: cadena): integer;
begin
  if (A = nil) then
    contarEnMarcas := 0
  else if (marca < A^.marca) then
    contarEnMarcas := contarEnMarcas(A^.HI, marca)
  else if (marca > A^.marca) then
    contarEnMarcas := contarEnMarcas(A^.HD, marca)
  else
    contarEnMarcas := contarLista(A^.autos);
end;

{ ---------- d) Agrupar por año ---------- }

procedure inicializarVector(var v: vectorAnios);
var
  i: integer;
begin
  for i := ANIO_INI to ANIO_FIN do
    v[i] := nil;
end;

procedure agruparPorAnio(A: arbolPatente; var v: vectorAnios);
begin
  if (A <> nil) then begin
    agruparPorAnio(A^.HI, v);
    agregarAdelante(v[A^.dato.anio], A^.dato);
    agruparPorAnio(A^.HD, v);
  end;
end;

procedure imprimirVector(v: vectorAnios);
var
  i: integer;
  L: lista;
begin
  for i := ANIO_INI to ANIO_FIN do begin
    writeln('Anio ', i, ':');
    L := v[i];
    while (L <> nil) do begin
      writeln('   ', L^.dato.patente, '  ', L^.dato.marca, '  ', L^.dato.modelo);
      L := L^.sig;
    end;
  end;
end;

{ ---------- e) Modelo por patente (árbol por patente) ---------- }

{ Retorna cadena vacía si la patente no existe }
function buscarModelo(A: arbolPatente; patente: cadena): cadena;
begin
  if (A = nil) then
    buscarModelo := ''
  else if (patente < A^.dato.patente) then
    buscarModelo := buscarModelo(A^.HI, patente)
  else if (patente > A^.dato.patente) then
    buscarModelo := buscarModelo(A^.HD, patente)
  else
    buscarModelo := A^.dato.modelo;
end;

{ ---------- f) Color por patente (árbol por marca) ---------- }

{ El árbol no está ordenado por patente: se recorre hasta encontrarla.
  Retorna cadena vacía si la patente no existe }
function buscarColor(A: arbolMarca; patente: cadena): cadena;
var
  L: lista;
  color: cadena;
begin
  color := '';
  if (A <> nil) then begin
    L := A^.autos;
    while (L <> nil) and (color = '') do begin
      if (L^.dato.patente = patente) then
        color := L^.dato.color;
      L := L^.sig;
    end;
    if (color = '') then
      color := buscarColor(A^.HI, patente);
    if (color = '') then
      color := buscarColor(A^.HD, patente);
  end;
  buscarColor := color;
end;

{ ---------- Programa principal ---------- }

var
  AP: arbolPatente;
  AM: arbolMarca;
  v: vectorAnios;
  marca, patente, resultado: cadena;

begin
  randomize;

  writeln('--- Autos generados ---');
  generarEstructuras(AP, AM);

  writeln;
  write('Ingrese una marca: ');
  readln(marca);
  marca := upcase(marca);
  writeln('b) Cantidad (arbol por patente): ', contarEnPatentes(AP, marca));
  writeln('c) Cantidad (arbol por marca): ', contarEnMarcas(AM, marca));

  writeln;
  writeln('d) Autos agrupados por año');
  inicializarVector(v);
  agruparPorAnio(AP, v);
  imprimirVector(v);

  writeln;
  write('Ingrese una patente: ');
  readln(patente);
  patente := upcase(patente);

  resultado := buscarModelo(AP, patente);
  if (resultado <> '') then
    writeln('e) Modelo: ', resultado)
  else
    writeln('e) No existe un auto con esa patente');

  resultado := buscarColor(AM, patente);
  if (resultado <> '') then
    writeln('f) Color: ', resultado)
  else
    writeln('f) No existe un auto con esa patente');
end.
