-- seed.sql · Datos de prueba FICTICIOS (Ley 1581 de 2012) · Mesa de ayuda de TI
-- Ejecutar DESPUÉS de esquema.sql, en el SQL Editor de Supabase.

-- 1. Técnicos
insert into tecnicos (nombre, especialidad) values
  ('Técnico Hardware', 'hardware'),
  ('Técnico Software', 'software'),
  ('Técnico Redes', 'red'), ('Técnico Accesos', 'accesos');

-- 2. Base de conocimiento (12 soluciones; no hay solución de cambio de contraseña a propósito)
insert into base_conocimiento (titulo, categoria, palabras_clave, pasos) values

('El computador no enciende', 'hardware', 'enciende, prende, energía, cargador',
'1. Verifique que el cable de poder esté bien conectado al equipo y a la toma de corriente.
2. Pruebe la toma con otro aparato o conecte el cargador en otro enchufe.
3. Si es portátil, conecte el cargador, espere 5 minutos y luego intente encender.
4. Desconecte todos los periféricos (USB, memorias, cables de video) e intente de nuevo.
5. Mantenga pulsado el botón de encendido 15 segundos, suéltelo y vuelva a encender.
6. Si no aparece ninguna luz ni sonido, no siga intentando: registre el caso para que un técnico revise el equipo.'),

('La impresora no imprime', 'hardware', 'impresora, imprime, etiquetas, cola',
'1. Revise que la impresora esté encendida, con papel y sin luces de error.
2. Verifique que el cable USB o la conexión de red esté firme.
3. En el computador abra Impresoras y escáneres y confirme que esté seleccionada como predeterminada.
4. Abra la cola de impresión y cancele los trabajos atascados.
5. Apague la impresora 30 segundos y vuelva a encenderla.
6. Reinicie el computador e intente imprimir una página de prueba.
7. Si persiste, informe el modelo de la impresora y el mensaje que muestra.'),

('Pantalla en negro o sin imagen', 'hardware', 'pantalla, negro, imagen, monitor',
'1. Confirme que el monitor esté encendido y que la luz indicadora no esté apagada.
2. Revise que los cables de video (HDMI, VGA o DisplayPort) y de poder estén bien conectados.
3. Mueva el mouse o presione una tecla por si el equipo estaba en reposo.
4. Con el botón del monitor, seleccione la entrada de video correcta.
5. Si es portátil, pruebe subir el brillo con las teclas de función.
6. Conecte el monitor a otro equipo, o pruebe otro cable, para saber si falla el monitor o el computador.
7. Si no hay imagen, registre el caso para revisión técnica.'),

('Teclado o mouse no responde', 'hardware', 'teclado, mouse, ratón',
'1. Desconecte el teclado o mouse y conéctelo en otro puerto USB.
2. Si es inalámbrico, cambie las pilas y verifique que el receptor USB esté conectado.
3. Revise que el interruptor de encendido del dispositivo esté activado.
4. Pruebe el dispositivo en otro computador para descartar que esté dañado.
5. Reinicie el computador.
6. Si sigue sin responder, solicite un reemplazo a través de un ticket.'),

('No hay internet o WiFi', 'red', 'internet, wifi, conexión, red',
'1. Verifique que el WiFi esté activado y que el modo avión esté desactivado.
2. Compruebe si otros dispositivos de su área tienen internet, para saber si el problema es general.
3. Desconéctese de la red WiFi y vuelva a conectarse.
4. Si usa cable, revise que el cable de red esté firme en el computador y en la pared.
5. Reinicie el computador.
6. Si el problema afecta a varias personas, informe el área y la hora en que empezó la falla para que un técnico revise el router o el switch.'),

('Conectarse a la VPN', 'red', 'vpn, remoto, teletrabajo',
'1. Verifique que tiene conexión a internet antes de abrir la VPN.
2. Abra el cliente de VPN de la empresa.
3. Seleccione el perfil o servidor corporativo.
4. Ingrese su usuario corporativo y siga el método de verificación que le pida el cliente.
5. Espere el mensaje de conectado y luego abra el recurso interno que necesita.
6. Si da error de conexión, cierre el cliente, ábralo de nuevo y reintente.
7. Si el error continúa, registre el mensaje exacto que aparece.'),

('Instalar software autorizado', 'software', 'instalar, programa, zoom, licencia',
'1. Confirme que el programa que necesita está en la lista de software autorizado de la empresa.
2. Descargue el instalador solo desde el sitio oficial del fabricante o desde el repositorio interno.
3. Cierre otros programas y ejecute el instalador.
4. Si pide permisos de administrador, solicite el apoyo de un técnico en lugar de saltarse el control.
5. Siga el asistente de instalación y reinicie el equipo si lo pide.
6. Si el programa requiere licencia, indique en el ticket el área y el motivo para gestionarla.'),

('Un programa no abre o se cierra solo', 'software', 'abre, cierra, error, programa',
'1. Anote el mensaje de error exacto o tome una captura de pantalla.
2. Cierre el programa por completo desde el Administrador de tareas e intente abrirlo de nuevo.
3. Reinicie el computador.
4. Verifique que tenga espacio libre en el disco y que Windows esté actualizado.
5. Intente abrir el programa como otro usuario o con otro archivo para saber si el problema es del archivo.
6. Si sigue fallando, registre el nombre del programa, su versión y el mensaje de error.'),

('Configurar el correo en el celular', 'software', 'correo, celular, outlook, configurar',
'1. Descargue la aplicación Outlook desde la tienda oficial de su celular.
2. Abra la aplicación y pulse Agregar cuenta.
3. Escriba su correo corporativo y pulse Continuar.
4. Ingrese su contraseña habitual y complete la verificación en dos pasos si la solicitan.
5. Acepte los permisos que pide la aplicación para sincronizar el correo.
6. Envíese un correo de prueba para confirmar que funciona.
7. Si no puede iniciar sesión, informe el mensaje que aparece. No escriba su contraseña en el ticket.'),

('Compartir pantalla en videollamada', 'software', 'compartir, pantalla, videollamada, teams',
'1. Únase a la reunión desde la aplicación de Teams o Zoom, no solo desde el navegador.
2. Pulse el botón Compartir en la barra de la reunión.
3. Elija compartir pantalla completa o una ventana específica.
4. Si desea compartir sonido, active la opción Incluir sonido del equipo.
5. Si el botón está bloqueado, pida al organizador que le dé permisos de presentador.
6. En Mac o Windows, revise que la aplicación tenga permiso de grabación de pantalla en la configuración del sistema.
7. Para dejar de compartir, pulse Dejar de compartir.'),

('Pedir acceso a una carpeta compartida', 'accesos', 'carpeta, acceso, permiso, compartida',
'1. Identifique la ruta o el nombre exacto de la carpeta compartida.
2. Confirme con su jefe inmediato que usted debe tener acceso.
3. Registre un ticket con la ruta de la carpeta, el tipo de acceso (solo lectura o edición) y el nombre de quien lo autoriza.
4. Un técnico aplicará el permiso una vez recibida la autorización.
5. Cierre sesión y vuelva a iniciar para que el permiso se actualice.
6. Pruebe abrir la carpeta y avise si sigue sin acceso.'),

('Equipo lento', 'hardware', 'lento, lentitud, demora',
'1. Guarde su trabajo y cierre los programas y pestañas del navegador que no use.
2. Reinicie el computador, porque muchos equipos pasan semanas sin reiniciarse.
3. Abra el Administrador de tareas y revise si algún programa usa casi toda la memoria o el procesador.
4. Verifique que tenga espacio libre en el disco (al menos 10 %).
5. Instale las actualizaciones pendientes de Windows.
6. Si sigue lento, indique desde cuándo ocurre y qué programa usaba, para que un técnico lo revise.');

-- 3. Tickets de prueba (32): TI-0001 a TI-0032
insert into tickets (radicado, fecha_creacion, solicitante, correo, area, descripcion, canal, categoria, prioridad, estado, tecnico_id, primera_respuesta, fecha_cierre, resuelto_con_kb) values
('TI-0001','2026-11-03 08:10:00-05','María Fernanda Ríos','mfernanda.rios@ejemplo.com','Contabilidad','El computador no enciende, ya probé en otro enchufe','formulario','hardware','alta','cerrado',1,'2026-11-03 08:35:00-05','2026-11-03 11:20:00-05',false),
('TI-0002','2026-11-03 09:30:00-05','Carlos Andrés Mejía','candres.mejia@ejemplo.com','Bodega','La impresora de etiquetas no imprime, la cola está llena','formulario','hardware','media','cerrado',1,'2026-11-03 10:15:00-05','2026-11-03 14:00:00-05',true),
('TI-0003','2026-11-04 07:50:00-05','Luisa Fernanda Torres','lfernanda.torres@ejemplo.com','Ventas','No tengo internet en mi puesto, el WiFi dice sin conexión','formulario','red','alta','cerrado',3,'2026-11-04 08:05:00-05','2026-11-04 09:10:00-05',true),
('TI-0004','2026-11-04 10:20:00-05','Jhon Alexander Ocampo','jalexander.ocampo@ejemplo.com','Gerencia','No puedo conectarme a la VPN desde mi casa','formulario','red','media','cerrado',3,'2026-11-04 11:00:00-05','2026-11-04 15:30:00-05',false),
('TI-0005','2026-11-05 08:45:00-05','Diana Carolina Bedoya','dcarolina.bedoya@ejemplo.com','Talento humano','Necesito instalar Zoom en mi equipo para una reunión','formulario','software','baja','cerrado',2,'2026-11-05 14:00:00-05','2026-11-06 09:00:00-05',true),
('TI-0006','2026-11-05 13:10:00-05','Andrés Felipe Cuéllar','afelipe.cuellar@ejemplo.com','Ventas','Olvidé mi contraseña del sistema de facturación y necesito restablecerla','formulario','accesos','media','cerrado',2,'2026-11-05 13:50:00-05','2026-11-05 16:00:00-05',false),
('TI-0007','2026-11-06 09:00:00-05','Paola Andrea Salazar','pandrea.salazar@ejemplo.com','Contabilidad','El programa contable se cierra solo al abrir el módulo de nómina','formulario','software','alta','cerrado',2,'2026-11-06 09:20:00-05','2026-11-06 14:30:00-05',false),
('TI-0008','2026-11-06 11:40:00-05','Sebastián Ortiz Vélez','sebastian.ortiz@ejemplo.com','Bodega','El mouse no responde, ya le cambié las pilas','formulario','hardware','baja','cerrado',1,'2026-11-06 15:00:00-05','2026-11-09 10:00:00-05',true),
('TI-0009','2026-11-09 08:20:00-05','Valentina Gómez Henao','valentina.gomez@ejemplo.com','Gerencia','Quiero configurar el correo en mi celular nuevo','formulario','software','baja','cerrado',2,'2026-11-09 10:30:00-05','2026-11-09 11:15:00-05',true),
('TI-0010','2026-11-09 14:05:00-05','Julián David Arango','jdavid.arango@ejemplo.com','Ventas','Necesito acceso a la carpeta compartida de Cotizaciones','formulario','accesos','media','cerrado',2,'2026-11-09 15:00:00-05','2026-11-10 10:00:00-05',false),
('TI-0011','2026-11-10 08:30:00-05','Natalia Restrepo Jaramillo','natalia.restrepo@ejemplo.com','Talento humano','Mi computador está muy lento desde ayer','formulario','hardware','media','cerrado',1,'2026-11-10 09:15:00-05','2026-11-10 16:45:00-05',false),
('TI-0012','2026-11-10 10:50:00-05','Hernán Darío Valencia','hdario.valencia@ejemplo.com','Bodega','La pantalla del computador de despachos quedó en negro','formulario','hardware','alta','cerrado',1,'2026-11-10 11:05:00-05','2026-11-10 13:30:00-05',false),
('TI-0013','2026-11-11 09:10:00-05','Claudia Marcela Patiño','cmarcela.patino@ejemplo.com','Contabilidad','No puedo compartir pantalla en Teams durante la reunión','claude_desktop','software','media','cerrado',2,'2026-11-11 09:40:00-05','2026-11-11 10:20:00-05',true),
('TI-0014','2026-11-11 15:20:00-05','Mauricio Herrera Soto','mauricio.herrera@ejemplo.com','Ventas','El WiFi de la sala de ventas se cae cada pocos minutos','formulario','red','media','cerrado',3,'2026-11-11 16:00:00-05','2026-11-13 09:00:00-05',false),
('TI-0015','2026-11-12 08:05:00-05','Juliana Muñoz Duque','juliana.munoz@ejemplo.com','Gerencia','No puedo imprimir los reportes de gerencia','formulario','hardware','media','cerrado',1,'2026-11-12 08:50:00-05','2026-11-12 12:00:00-05',false),
('TI-0016','2026-11-12 11:30:00-05','Esteban Cardona Ruiz','esteban.cardona@ejemplo.com','Talento humano','Solicito un adaptador y un cable para conectar el proyector de la sala de reuniones','formulario','otro','baja','cerrado',2,'2026-11-12 16:00:00-05','2026-11-13 11:00:00-05',false),
('TI-0017','2026-11-13 09:25:00-05','Laura Camila Vargas','lcamila.vargas@ejemplo.com','Contabilidad','Se bloqueó mi usuario y necesito cambiar la contraseña del correo','formulario','accesos','media','cerrado',2,'2026-11-13 09:50:00-05','2026-11-13 11:10:00-05',false),
('TI-0018','2026-11-13 14:40:00-05','Óscar Iván Londoño','oivan.londono@ejemplo.com','Bodega','El teclado de recepción no escribe algunas teclas','formulario','hardware','baja','cerrado',1,'2026-11-16 08:30:00-05','2026-11-16 09:30:00-05',false),
('TI-0019','2026-11-16 08:15:00-05','Adriana Lucía Ospina','alucia.ospina@ejemplo.com','Ventas','No me prende el computador y tengo reunión con un cliente en una hora','formulario','hardware','alta','cerrado',1,'2026-11-16 08:30:00-05','2026-11-16 10:45:00-05',false),
('TI-0020','2026-11-17 09:40:00-05','Felipe Giraldo Mora','felipe.giraldo@ejemplo.com','Gerencia','No logro entrar a la VPN, me sale error de conexión','claude_desktop','red','media','cerrado',3,'2026-11-17 10:10:00-05','2026-11-17 11:30:00-05',true),
('TI-0021','2026-11-18 10:00:00-05','Marcela Rojas Beltrán','marcela.rojas@ejemplo.com','Contabilidad','Necesito permiso de edición en la carpeta de Cierre contable','formulario','accesos','alta','cerrado',2,'2026-11-18 10:20:00-05','2026-11-18 13:00:00-05',false),
('TI-0022','2026-11-19 08:50:00-05','Brayan Stiven Mosquera','brayan.mosquera@ejemplo.com','Bodega','El programa de inventario se cierra al iniciar','formulario','software','media','en curso',2,'2026-11-19 09:30:00-05',null,false),
('TI-0023','2026-11-19 15:10:00-05','Karen Dayana Zapata','kdayana.zapata@ejemplo.com','Talento humano','No tengo internet por cable en la oficina de selección','formulario','red','media','cerrado',3,'2026-11-19 15:40:00-05','2026-11-20 09:00:00-05',true),
('TI-0024','2026-11-20 11:20:00-05','Ricardo Peña Gaviria','ricardo.pena@ejemplo.com','Gerencia','Perdí la clave del portal de proveedores, necesito que me la restablezcan','formulario','accesos','media','escalado',2,null,null,false),
('TI-0025','2026-11-23 08:40:00-05','Sandra Milena Ríos','smilena.rios@ejemplo.com','Ventas','La impresora de facturas imprime las hojas con rayas','formulario','hardware','media','cerrado',1,'2026-11-23 09:10:00-05','2026-11-23 15:00:00-05',false),
('TI-0026','2026-11-25 10:30:00-05','Gloria Inés Castaño','gines.castano@ejemplo.com','Bodega','La red de la bodega no tiene conexión desde la mañana','formulario','red','alta','cerrado',3,'2026-11-25 10:45:00-05','2026-11-25 13:15:00-05',false),
-- Tickets abiertos con fecha relativa (para la demo de altas por vencer)
('TI-0027', now() - interval '1 hour','Isabel Cristina Naranjo','icristina.naranjo@ejemplo.com','Gerencia','El portátil de la gerente se cayó y no enciende, tiene junta directiva hoy','formulario','hardware','alta','abierto',1,null,null,false),
('TI-0028', now() - interval '3 hours','Camilo Andrés Pineda','candres.pineda@ejemplo.com','Ventas','No hay internet en toda el área de ventas, no podemos cotizar','formulario','red','alta','abierto',3,null,null,false),
('TI-0029', now() - interval '2 hours 30 minutes','Yesica Paola Quintero','ypaola.quintero@ejemplo.com','Contabilidad','El sistema de facturación no abre y hoy es el cierre de facturación','formulario','software','alta','abierto',2,null,null,false),
('TI-0030', now() - interval '5 hours','Mateo Echeverri Lara','mateo.echeverri@ejemplo.com','Talento humano','Outlook no abre y me muestra un error al iniciar','formulario','software','media','abierto',2,null,null,false),
('TI-0031', now() - interval '20 hours','Lorena Patricia Montoya','lpatricia.montoya@ejemplo.com','Ventas','Consulta sobre el horario del mantenimiento programado de los equipos','formulario','otro','baja','abierto',2,null,null,false),
('TI-0032', now() - interval '8 hours','Kevin Santiago Duarte','ksantiago.duarte@ejemplo.com','Bodega','El monitor del puesto de despachos parpadea todo el tiempo','formulario','hardware','media','abierto',1,null,null,false);

-- 4. Avanzar el contador de radicados (si no, el primer ticket real chocaría con TI-0001)
select setval('ticket_seq', 32);
