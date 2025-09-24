USE Restaurante;

-- 1. ¿Cuál es la cantidad total que gastó cada cliente en el restaurante?
select s.customer_id, sum(m.price) as total_gastado
from sales s
join menu m on s.product_id = m.product_id
group by s.customer_id;

-- 2. ¿Cuántos días ha visitado cada cliente el restaurante?
select customer_id, count(distinct order_date) as dias_visitados
from sales
group by customer_id;

-- 3. ¿Cuál fue el primer artículo del menú comprado por cada cliente?
select s.customer_id, m.product_name
from sales s
join menu m on s.product_id = m.product_id
where s.order_date = (
  select min(s2.order_date)
  from sales s2
  where s2.customer_id = s.customer_id
);

-- 4. ¿Cuál es el artículo más comprado en el menú y cuántas veces lo compraron todos los clientes?
select m.product_name, count(*) as veces_comprado
from sales s
join menu m on s.product_id = m.product_id
group by m.product_name
having count(*) = (
  select max(cnt)
  from (
    select count(*) as cnt
    from sales
    group by product_id
  ) t
);

-- 5. ¿Qué artículo fue el más popular para cada cliente?
select t.customer_id, m.product_name, t.veces
from (
  select s.customer_id, s.product_id, count(*) as veces
  from sales s
  group by s.customer_id, s.product_id
) t
join menu m on m.product_id = t.product_id
where t.veces = (
  select max(x.cnt)
  from (
    select count(*) as cnt
    from sales s2
    where s2.customer_id = t.customer_id
    group by s2.product_id
  ) x
);

-- 6. ¿Qué artículo compró primero el cliente después de convertirse en miembro?
select mbr.customer_id, mn.product_name
from members mbr
join sales s on s.customer_id = mbr.customer_id
join menu mn on mn.product_id = s.product_id
where s.order_date = (
  select min(s2.order_date)
  from sales s2
  where s2.customer_id = mbr.customer_id
    and s2.order_date >= mbr.join_date
);

-- 7. ¿Qué artículo se compró justo antes de que el cliente se convirtiera en miembro?
select mbr.customer_id, mn.product_name
from members mbr
join sales s on s.customer_id = mbr.customer_id
join menu mn on mn.product_id = s.product_id
where s.order_date = (
  select max(s2.order_date)
  from sales s2
  where s2.customer_id = mbr.customer_id
    and s2.order_date < mbr.join_date
);

-- 8. ¿Cuál es el total de artículos y la cantidad gastada por cada miembro antes de convertirse en miembro?
select mbr.customer_id, count(*) as total_articulos, sum(mn.price) as total_gastado
from members mbr
join sales s on s.customer_id = mbr.customer_id
join menu mn on mn.product_id = s.product_id
where s.order_date < mbr.join_date
group by mbr.customer_id;

-- 9. Si cada \$1 gastado equivale a 10 puntos y el sushi tiene un multiplicador de puntos 2x, ¿Cuántos puntos tendría cada cliente?
select s.customer_id,
       sum(
         mn.price * 10 * case when mn.product_name = 'sushi' then 2 else 1 end
       ) as puntos
from sales s
join menu mn on mn.product_id = s.product_id
group by s.customer_id;

-- 10. En la primera semana después de que un cliente se une al programa (incluida la fecha de ingreso), gana el doble de puntos en todos los artículos, no solo en sushi. ¿Cuántos puntos tienen los clientes A y B a fines de enero?
select mbr.customer_id,
       sum(
         mn.price * 10 *
         case
           when s.order_date >= mbr.join_date
            and s.order_date <= date_add(mbr.join_date, interval 6 day)
           then 2
           else case when mn.product_name = 'sushi' then 2 else 1 end
         end
       ) as puntos_hasta_fin_de_enero
from members mbr
join sales s on s.customer_id = mbr.customer_id
join menu mn on mn.product_id = s.product_id
where s.order_date >= mbr.join_date
  and s.order_date <= '2021-01-31'
group by mbr.customer_id;

-- 11. Suposición: Solo los clientes que son miembros reciben puntos al comprar artículos, los puntos los reciben en las órdenes iguales o posteriores a la fecha en la que se convierten en miembros. Solo las órdenes de la primera semana en la que se convierten en miembros suman 20 puntos para todos los artículos.
select mbr.customer_id,
sum(mn.price * 20) as puntos_primera_semana
from members mbr
join sales s on s.customer_id = mbr.customer_id
join menu mn on mn.product_id = s.product_id
where s.order_date >= mbr.join_date
and s.order_date <= date_add(mbr.join_date, interval 6 day)
group by mbr.customer_id;
