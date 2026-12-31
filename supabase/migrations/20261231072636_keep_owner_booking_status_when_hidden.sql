create or replace function public.get_customer_booking_status(p_booking_code text, p_phone text)
returns table(booking_code text, booking_id uuid, customer_name text, service text, service_date date, start_time time, status text, founder_contact text)
language sql stable security definer set search_path = ''
as $function$
 select b.booking_code,b.id,b.customer_name,b.service,b.service_date,b.start_time,b.status,
 case when b.status in ('Accepted','Completed') then b.founder_contact_shared else null end
 from public.bookings b
 where upper(b.booking_code)=upper(trim(p_booking_code))
 and regexp_replace(coalesce(b.phone,''),'[^0-9]','','g')=regexp_replace(coalesce(p_phone,''),'[^0-9]','','g')
 and length(regexp_replace(coalesce(p_phone,''),'[^0-9]','','g'))=10
 and (b.hidden_from_customers=false or b.customer_user_id=auth.uid())
 limit 1;
$function$;

create or replace function public.get_customer_booking_status(p_booking_id uuid, p_phone text)
returns table(booking_id uuid, customer_name text, service text, service_date date, start_time time, status text, founder_contact text)
language sql stable security definer set search_path = 'public'
as $function$
 select b.id,b.customer_name,b.service,b.service_date,b.start_time,b.status,
 case when b.status in ('Accepted','Completed') then b.founder_contact_shared else null end
 from public.bookings b
 where b.id=p_booking_id
 and regexp_replace(coalesce(b.phone,''),'[^0-9]','','g')=regexp_replace(coalesce(p_phone,''),'[^0-9]','','g')
 and length(regexp_replace(coalesce(p_phone,''),'[^0-9]','','g'))=10
 and (b.hidden_from_customers=false or b.customer_user_id=auth.uid())
 limit 1;
$function$;