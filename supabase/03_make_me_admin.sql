-- Run AFTER you have created your own account in the app (Sign up) and confirmed your email.
update public.profiles
set role = 'admin', active = true, initials = 'PU', name = 'Pramod Uprety', phone = '0498 503 171'
where email = 'pramod.uprety@beg-luxomat.au';
