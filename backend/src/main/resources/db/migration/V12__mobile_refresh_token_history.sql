CREATE TABLE public.mobil_kullanilmis_refresh_tokenlar (
    token_hash VARCHAR(64) PRIMARY KEY CHECK (token_hash ~ '^[0-9a-f]{64}$'),
    oturum_id UUID NOT NULL REFERENCES public.mobil_oturumlar(id) ON DELETE CASCADE
);

CREATE INDEX ix_kullanilmis_refresh_oturum
    ON public.mobil_kullanilmis_refresh_tokenlar (oturum_id);
