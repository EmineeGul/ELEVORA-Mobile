INSERT INTO public.roller (rol_kodu, rol_adi)
VALUES ('COMPANY_ADMIN', 'Şirket Admini'), ('FIELD_PERSONNEL', 'Saha Personeli')
ON CONFLICT (rol_kodu) DO NOTHING;
