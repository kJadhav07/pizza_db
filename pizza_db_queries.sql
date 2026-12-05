create database pizza_db;
use pizza_db;
select * from pizza_types;

#1 Retrieve the total number of orders placed. 
select count(order_id) from orders;

#2 Calculate the total revenue generated from pizza sales.
select sum(od.quantity * p.price)from order_details od join pizzas p on od.pizza_id =p.pizza_id;

#3 Identify the highest-priced pizza.
select * from pizzas where price=(select max(price) from pizzas);

#4 Identify the most common pizza size ordered. 
select  p.size ,count(*), sum(od.quantity) from order_details od join pizzas p on od.pizza_id= p.pizza_id 
group by p.size order by size limit 1;

#5 List the top 5 most ordered pizza types along with their quantities. 
select t.name ,sum(od.quantity) as total from order_details od join pizzas p on od.pizza_id =p.pizza_id 
join pizza_types t on p.pizza_type_id = t.pizza_type_id group by t.name order by total desc limit 5;
#select p.pizza_type_id ,sum(od.quantity)  as total from order_details od join pizzas p on od.pizza_id = p.pizza_id group by p.pizza_type_id
#order by total  desc limit 5; 

#6 Join the necessary tables to find the total quantity of each pizza category ordered. 
select t.category,sum(od.quantity) as total from order_details od join pizzas p on od.pizza_id =p.pizza_id 
join pizza_types t on t. pizza_type_id= p.pizza_type_id group by t.category order by total;
 
#7 Determine the distribution of orders by hour of the day. 
select hour(time) as hour ,count(order_id) as total from orders group by hour(time) order by hour;

#8 Join relevant tables to find the category-wise distribution of pizzas. 
select t.category ,count(p.pizza_id) as total from pizzas p join pizza_types t on p.pizza_type_id= t.pizza_type_id 
group by t.category order by total;

#9 Group the orders by date and calculate the average number of pizzas ordered per day. 
select avg (daily_pizza) as avg_pizzas_per_day from(select o.date ,sum(od.quantity) as daily_pizza from orders o 
join order_details od on o.order_id=od.order_id group by o.date)as daily_totals;

#10 Determine the top 3 most ordered pizza types based on revenue
select t.name, sum(od.quantity * p.price) as revenue from order_details od join pizzas p on od.pizza_id = p.pizza_id
join pizza_types t on p.pizza_type_id = t.pizza_type_id group by t.name order by revenue desc limit 3;

#11 Calculate the percentage contribution of each pizza type to total revenue. 
select t.name, round(sum(od.quantity * p.price), 2) as revenue, round(sum(od.quantity * p.price) * 100 /
(select sum(od.quantity * p.price) from order_details od join pizzas p on od.pizza_id = p.pizza_id), 2) as percentage
from order_details od join pizzas p on od.pizza_id = p.pizza_id join pizza_types t on p.pizza_type_id = t.pizza_type_id
group by t.name order by revenue desc;

#12 Analyze the cumulative revenue generated over time.
select  month, revenue, sum(revenue) over (order by month) as cumulative_revenue 
from(select date_format(o.date, '%Y-%m') as month, sum(od.quantity * p.price) as revenue from orders o
join order_details od on o.order_id = od.order_id join pizzas p on od.pizza_id = p.pizza_id
group by date_format(o.date, '%Y-%m')) as m;

#13 Determine the top 3 most ordered pizza types based on revenue for each pizza category. 
select category, name, revenue from (select t.category, t.name, sum(od.quantity * p.price) as revenue,
row_number() over (partition by t.category order by sum(od.quantity * p.price) desc) as rn from order_details od
join pizzas p on od.pizza_id = p.pizza_id join pizza_types t on p.pizza_type_id = t.pizza_type_id
group by t.category, t.name) as ranked where rn <= 3 order by category, rn;

