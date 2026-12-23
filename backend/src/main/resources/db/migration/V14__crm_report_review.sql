-- Keep assignment and reviewer references outside the immutable report snapshot.
ALTER TABLE onay_islemleri
    ADD COLUMN crm_atama_id bigint,
    ADD COLUMN mobil_olay_id bigint REFERENCES gorev_islem_gecmisi(id),
    ADD COLUMN crm_degerlendiren_id bigint,
    ADD COLUMN crm_degerlendiren_adi text,
    ADD CONSTRAINT uq_onay_mobil_olay UNIQUE (mobil_olay_id);
