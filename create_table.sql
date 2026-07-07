CREATE TABLE if not exists clients (
    id serial primary key,
    client_name varchar(50) not null
);

create table if not exists citys(
    id serial primary key ,
    city_name varchar(50) not null
);

create table if not exists categorys (
    id serial primary key,
    category_name varchar (100) not null
);

create table if not exists distributioncenter (
    id serial primary key ,
    center_name varchar(50) not null
);

create table if not exists products(
    id serial primary key ,
    product_name varchar(100) not null ,
    stock integer not null,
    category_id integer not null ,
    foreign key (category_id) references categorys(id)
    on delete restrict on update cascade ,
    distributioncenter_id integer not null ,
    foreign key (distributioncenter_id) references distributioncenter(id)
    on delete restrict on update cascade ,
    price decimal(10,2) not null
);

create table if not exists orders (
    id serial primary key ,
    orderID integer not null unique ,
    quantity integer not null ,
    product_id integer not null,
    foreign key (product_id) references products(id)
    on delete restrict on update cascade,
    client_id integer not null ,
    foreign key (client_id) references clients(id)
    on delete restrict on update cascade ,
    city_id integer not null ,
    foreign key (city_id) references citys(id)
    on delete restrict on update cascade
);