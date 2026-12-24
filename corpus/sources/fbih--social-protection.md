# Sources: Federation of BiH: social protection, persons with disabilities

Part of `corpus/sources/fbih.md`, which names the other parts. The law on the basics of social protection (MH-1536), with the list of the laws that ended parts of it, is in `corpus/sources/fbih--health-and-pensions.md`.

## Material support of persons with disabilities (MH-1547)

`corpus/fbih/zakon-o-jedinstvenim-nacelima-i-okviru-materijalne-podrske-licima-sa-invaliditetom-u-federaciji-bosne-i-hercegovine`, built by `scripts/corpus/fbih_disability_support.py`. Read on 2026-12-24.

| Text | Where | Use |
|---|---|---|
| 13/25 (21. 2. 2025), gazette pages (Bosnian text whole, then the start of the Croatian one), text layer | `https://api.fmrsp.gov.ba/files/15cd5886-d1e0-4075-a283-74f6f0d93d00` | base text |
| 36/26 (15. 5. 2026), Bosnian, as adopted | `https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2026/Prijedlog%20zakona%20jedinstvena%20nacela_invalidi-%20bos.pdf` | applied; gazette page not read |

- **Certificate.** The Ministry's server sends no intermediate; the script fetches it from `http://crt.sectigo.com/SectigoPublicServerAuthenticationCADVR36.crt` (the address in the certificate) and verification stays on.
- **Act lists** 2025 and 2026 (`gazette_toc.py --gazette fbih`, 100 issues each; INVALIDITET, MEDICINSKO VJEŠTAČENJE, OŠTEĆENJA ORGANIZMA): no other amendment.
- **Bylaws seen there by title, not read or ingested**: Pravilnik o ocjenjivanju oštećenja organizma osoba sa invaliditetom 41/25 (4. 6. 2025); Uputstvo o načinu isplate novčanih primanja lica sa invaliditetom i o načinu vođenja evidencija o
  korisnicima prava 76/25 (3. 10. 2025). No title among the hits is a rule on the verification of čl. 40.
