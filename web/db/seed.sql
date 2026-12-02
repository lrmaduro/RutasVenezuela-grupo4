insert into items (nombre) values
  ('Parque Nacional Canaima'),
  ('Médanos de Coro'),
  ('Colonia Tovar')
on conflict (nombre) do nothing;
