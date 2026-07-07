--consulta 1
select 
p.product_name,
p.stock 
from products p 
order by p.stock
--consulta 2
select
    ci.city_name,
    count(o.quantity)
from orders o join citys ci on o.city_id = ci.id
group by ci.city_name
--consula 3
select
    ca.category_name as nombre_de_la_categoria,
    (p.price * o.quantity) as total
from categorys ca join products p  on p.category_id = ca.id
join orders o on o.product_id = p.id
group by ca.category_name, o.quantity, p.price order by total desc
--consulta 4
select p.product_name, p.stock from products p order by p.stock asc limit 3
--consulta 5
select
    cl.client_name,
    count(o.quantity) as total
from orders o join clients cl on o.city_id = cl.id
group by cl.client_name order by total desc ;