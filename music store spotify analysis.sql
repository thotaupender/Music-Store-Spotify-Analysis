create database project4;
use project4;
-- 1. Genre and MediaType
CREATE TABLE Genre (
	genre_id INT PRIMARY KEY,
	name VARCHAR(120)
);

select * from Genre;

CREATE TABLE MediaType (
	media_type_id INT PRIMARY KEY,
	name VARCHAR(120)
);

-- 2. Employee

CREATE TABLE Employee (
	employee_id INT PRIMARY KEY,
	last_name VARCHAR(120),
	first_name VARCHAR(120),
	title VARCHAR(120),
	reports_to INT,
    levels VARCHAR(255),
	birthdate DATE,
	hire_date DATE,
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100)
);

-- 3. Customer
CREATE TABLE Customer (
	customer_id INT PRIMARY KEY,
	first_name VARCHAR(120),
	last_name VARCHAR(120),
	company VARCHAR(120),
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100),
	support_rep_id INT,
	FOREIGN KEY (support_rep_id) REFERENCES Employee(employee_id)
);

-- 4. Artist
CREATE TABLE Artist (
	artist_id INT PRIMARY KEY,
	name VARCHAR(120)
);

-- 5. Album
CREATE TABLE Album (
	album_id INT PRIMARY KEY,
	title VARCHAR(160),
	artist_id INT,
	FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
);

-- 6. Track
CREATE TABLE Track (
	track_id INT PRIMARY KEY,
	name VARCHAR(200),
	album_id INT,
	media_type_id INT,
	genre_id INT,
	composer VARCHAR(220),
	milliseconds INT,
	bytes INT,
	unit_price DECIMAL(10,2),
	FOREIGN KEY (album_id) REFERENCES Album(album_id),
	FOREIGN KEY (media_type_id) REFERENCES MediaType(media_type_id),
	FOREIGN KEY (genre_id) REFERENCES Genre(genre_id)
);

-- 7. Invoice
CREATE TABLE Invoice (
	invoice_id INT PRIMARY KEY,
	customer_id INT,
	invoice_date DATE,
	billing_address VARCHAR(255),
	billing_city VARCHAR(100),
	billing_state VARCHAR(100),
	billing_country VARCHAR(100),
	billing_postal_code VARCHAR(20),
	total DECIMAL(10,2),
	FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

-- 8. InvoiceLine
CREATE TABLE InvoiceLine (
	invoice_line_id INT PRIMARY KEY,
	invoice_id INT,
	track_id INT,
	unit_price DECIMAL(10,2),
	quantity INT,
	FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

-- 9. Playlist
CREATE TABLE Playlist (
 	playlist_id INT PRIMARY KEY,
	name VARCHAR(255)
);

-- 10. PlaylistTrack
CREATE TABLE PlaylistTrack (
	playlist_id INT,
	track_id INT,
	PRIMARY KEY (playlist_id, track_id),
	FOREIGN KEY (playlist_id) REFERENCES Playlist(playlist_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

-- 1. Who is the senior most employee based on job title?
select 
    employee_id,
    first_name,
    last_name,
    title
from employee
order by title desc
limit 1;

-- 2. Which countries have the most Invoices?
select 
     billing_country as country,
     count(*) as number_of_invoice
from invoice
        group by country order by number_of_invoice desc;

-- 3. What are the top 3 values of total invoice?
select * from invoice order by total desc limit 3;

-- 4. Which city has the best customers? - We would like to throw a promotional Music Festival in 
-- the city we made the most money. Write a query that returns one city that has the highest sum 
-- of invoice totals. Return both the city name & sum of all invoice totals.
select 
     t2.city as city ,
     sum(t1.total) as total_invoice 
from 
    invoice as t1 
inner join  
        customer  as t2 on t1.customer_id = t2.customer_id
group by  city order by total_invoice desc limit 1;

-- 5. Who is the best customer? - The customer who has spent the most money will be declared 
-- the best customer. Write a query that returns the person who has spent the most money.
select 
      t1.customer_id as customer_id,
      t1.first_name as first_name,
      t1.last_name as last_name,
      sum(t2.total) as total_
from customer AS t1
inner join 
        invoice as t2 ON t1.customer_id = t2.customer_id 
group by 
      customer_id,first_name,last_name
order by total_ desc
limit 1;

-- 6. Write a query to return the email, first name, last name, & Genre of all Rock Music listeners. 
-- Return your list ordered alphabetically by email starting with A.
select 
      distinct t1.first_name  as first_name,
	  t1.last_name as last_name,
      t1.email as email
from customer as t1 
join invoice as t2 on t1.customer_id = t2.customer_id
join invoiceline as t3 on t2.invoice_id = t3.invoice_id
join track as t4 on t3.track_id = t4.track_id
join genre as t5 on t4.genre_id = t5.genre_id
where t5.name = 'Rock' and email like "a%";


-- 7. Let's invite the artists who have written the most rock music in our dataset. 
-- Write a query that returns the Artist name and total track count of the top 10 rock bands.
select 
      t1.name as artist_name,
      count(t3.track_id) as number_tracks
 from artist as t1 
 inner join 
        album as t2 on t1.artist_id = t2.artist_id 
inner join 
        track as t3 on t2.album_id = t3.album_id 
inner join  
        genre as t4 on  t4.genre_id = t3.genre_id
where t4.name = 'Rock'  
        group by artist_name order by number_tracks desc
limit 10;

-- 8. Return all the track names that have a song length longer than the average song length.
-- Return the Name and Milliseconds for each track. Order by the song length, with the longest 
-- songs listed .
select 
     name ,
     milliseconds 
from track where milliseconds > (select avg(milliseconds) from track) 
       order by milliseconds;
   
  -- 9. Find how much amount is spent by each customer on artists? Write a query to return 
  -- customer name, artist name and total spent 
  
select 
    t1.first_name,
    t1.last_name,
    t6.name as artist_name,
    sum(t4.unit_price * t4.quantity) as total_spent
from customer as t1
join invoice as t2 on t1.customer_id = t2.customer_id
join invoiceline as t4 on t2.invoice_id = t4.invoice_id
join track as t3 on t4.track_id = t3.track_id
join album as t5 on t3.album_id = t5.album_id
join artist as t6 on t5.artist_id = t6.artist_id
group by t1.first_name, t1.last_name, t6.name
order by t1.first_name, total_spent desc;


-- 10. We want to find out the most popular music Genre for each country. We determine the most
-- popular genre as the genre with the highest amount of purchases. Write a query that returns each 
-- country along with the top Genre. For countries where the maximum number of purchases is shared, 
-- return all Genres
select 
    country,
    genre,
    popular_genre
  from  (
  select 
        t1.country as country,
        t5.name as genre,
        count(*) as popular_genre,
        rank() over(partition by t1.country order by count(t5.name) desc) as genre_rank
    from customer as t1 
    join invoice as t2 on t1.customer_id = t2.customer_id
    join invoiceline as t3 on t2.invoice_id = t3.invoice_id
    join track as t4 on t3.track_id = t4.track_id
    join genre as t5 on t4.genre_id = t5.genre_id
    group by country, genre)
    as ranked
where genre_rank = 1
order by country;
  

-- 11. Write a query that determines the customer that has spent the most on music for each country.
-- Write a query that returns the country along with the top customer and how much they spent. For 
-- countries where the top amount spent is shared, provide all customers who spent this amount

with spende_details as (
select 
     t1.first_name as fisrt_name,
     t1.last_name as last_name,
     t1.country as country ,
     sum(total) as total_spend from customer as t1 
join invoice as t2 on 
t1.customer_id = t2.customer_id group by fisrt_name,last_name,country),
country_max_spenders as (
select country ,max(total_spend) as max_spend
from spende_details group by country )

select 
t1.fisrt_name as first_name,
t1.last_name as last_name,
t1.country as country,
 t2.max_spend as max_spend
 from spende_details as t1 
 join 
     country_max_spenders as t2 on t1.country = t2.country
order by  country;







