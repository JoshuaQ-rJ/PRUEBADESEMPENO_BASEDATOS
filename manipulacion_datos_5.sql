--insercion
insert into clients (id, client_name)
VALUES (10, 'Joshua_coder');
insert into orders(id, orderid, quantity, product_id, client_id, city_id, order_date)
VALUES (21,'O1021',1,1,10,4,'2025-07-06')
--actualizacion
update distributioncenter
set center_name = 'North Center - update'
where center_name = 'North Center'
--eliminacion
delete from products
where product_name = 'Pasta'

