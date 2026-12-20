import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0632, cross-check (MH-721)

Second formalization, written without reading `BihLaw.Findings.Bih0632` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-721 and the texts in
`corpus/fbih/uredba-o-sumama/` (Uredba o šumama, Službene novine Federacije BiH 83/09 with 26/10, 38/10 and
60/11 applied by the project; no amending decree read touches čl. 38; čl. 46 st. 5 was inserted by 26/10 čl. 7;
the correction 33/10 is not read, `meta.json` notes) and
`corpus/fbih/naputak-o-nacinu-obracunavanja-rokovima-i-postupku-placanja-naknada-za-zastitu-i-unaprjedjenje-suma/`
(the federal minister's Naputak, 44/10, in force 29. 7. 2010, never amended; its points are cited as `čl. N`).

**The texts.**

* Uredba čl. 38 st. 2: "Dozvolu za krčenje šuma donosi Federalno ministarstvo …"; st. 3: "Zahtjev za krčenje
  šuma može podnijeti samo vlasnik, koncesionar i drugo ovlašteno lice …"; st. 5: "Dozvola za promjenu namjene
  šumskog zemljišta važi godinu dana od dana njenog izdavanja."; st. 6: "Podnosilac zahtjeva obavezan je prije
  započinjanja radova uplatiti naknadu čija vrijednost se određuje u visini troškova podizanja i održavanja
  novih šuma … i tržišnoj vrijednosti drveta koja se dobije sječom."
* Uredba čl. 46 st. 2 tač. d lists the charge "u postupku promjene namjene šuma i šumskog zemljišta iz člana 38.
  stav 6."; st. 5 (26/10): "Način obračunavanja, rokovi i postupak plaćanja naknada propisanih ovom Uredbom vrši
  se u skladu sa uputstvom Federalnog ministarstva."
* Naputak preamble: "Temeljem članka 46. stavak 5. Uredbe o šumama …, federalni ministar … donosi"; point 1:
  the Naputak prescribes the manner of calculating and paying the charges "propisanih Uredbom o šumama"; point 4
  tač. d: "naknada u postupku promjene namjene šuma i šumskog zemljišta (krčenje šume) iz članka 38. stavak 6.
  Uredbe"; point 20: "Obveznik uplate naknade u postupku promjene namjene šuma i šumskog zemljišta (krčenje šume)
  je vlasnik, koncesionar i druga ovlaštena osoba sukladno odredbama Uredbe o šumama."; point 22: "Rok za
  plaćanje naknade je godinu dana od dana izdavanja rješenja o promjeni namjene šumskog zemljišta."

**The norms.**

* *Duty* (Uredba čl. 38 st. 6): the applicant (an owner, concessionaire or other authorised person, st. 3)
  to whom the permit for clearing / for changing the purpose of forest land has been issued (st. 2, 5) pays
  the charge before the works begin: a payment day strictly before the day works begin ("prije").
* *Permission* (Naputak point 22, with points 4 tač. d and 20): the same payer pays the same charge within one
  year of the decision on the change of purpose being issued; a payment on any day of that year is timely.
  Read as a permission, as the project reads a payment term ("A permitted period longer than a required one",
  `docs/patterns.md`, BIH-0045): within the term the payer is not late. "Godinu dana" is taken as at least
  365 days (no year is shorter), so the permission is written as `paymentDay ≤ 365`, its narrowest form.
* The Uredba's permit ("dozvola", issued by the Federal Ministry) and the Naputak's "rješenje o promjeni
  namjene šumskog zemljišta" are read as the same act: the permit is issued as a decision, and the Naputak names
  no other decision in the procedure of čl. 38. Days are counted from that issue.
* Out of the model: the charge owed by a lessee (čl. 40 st. 4) or holder of an easement (čl. 41 st. 4) "bez
  provođenja procedure za krčenje šume"; whether "prije započinjanja radova" reaches them is not needed, so the
  situation is the clearing procedure of čl. 38 only, in both norms alike.

**The witness.** The Federal Ministry issues a clearing permit to an owner on day 0; the works begin on day 30
(within the permit's year, st. 5); the owner pays the charge on day 200. The Naputak's term (one year) makes the
payment timely; the Uredba required it before day 30.

**Temporal scope.** The Naputak entered into force on 29. 7. 2010 (published 28. 7. 2010, point 54); the
Uredba applied from 31. 12. 2009 until six months after the Constitutional Court's judgment U-28/10 was published
(34/11 of 6. 6. 2011; `corpus/notes/fbih.md`). The witness lies in that window (a permit issued in, say, August
2010); dates are not modelled, since both norms are unchanged throughout it.

**Priority.** Both acts are `.bylaw` of the Federation in `Rank`, which has no step between a Government decree
and a minister's instruction. The Naputak is issued on the basis of the Uredba ("Temeljem članka 46. stavak 5.
Uredbe o šumama") to implement the charges "propisanih Uredbom o šumama" (point 1): it is the lower act, and
the Uredba's norm is given `outranks` for the Naputak only, from those two quoted clauses (the `superior` basis,
which decides but does not settle). Čl. 46 st. 5 delegates the "rokovi" of payment, but of the charges "propisanih
ovom Uredbom", and čl. 38 st. 6 itself fixes when this one is due; a delegation to an implementing instruction is
not read as a clause that the decree's own term gives way to it (`yields` is left unset; `settled_if_delegation_yields`
shows that the other reading would settle the collision for the Naputak, so the conflict rests on this one).
*Lex posterior* points to the Naputak (29. 7. 2010 against 31. 12. 2009); the two scopes are the same, so
*specialis* points nowhere; superior points to the Uredba. No reconciling rule decides it: a genuine conflict.
-/

namespace BihLaw.Findings.Bih0632CrossCheck

open BihLaw

/-- A charge for changing the purpose of forest land, owed in the clearing procedure of čl. 38. Days are
counted from the issue of the permit (the decision on the change of purpose). -/
structure Situation where
  /-- the applicant is an owner, concessionaire or other authorised person (Uredba čl. 38 st. 3; Naputak
  point 20 "vlasnik, koncesionar i druga ovlaštena osoba") -/
  entitledApplicant : Bool
  /-- the Federal Ministry has issued the permit for clearing / the decision on the change of purpose of
  forest land (čl. 38 st. 2, 5; Naputak point 22 "rješenja o promjeni namjene šumskog zemljišta") -/
  permitIssued : Bool
  /-- the day, counted from the issue of the permit, on which the works begin -/
  worksStartDay : Nat
  deriving DecidableEq, Repr

/-- The day, counted from the issue of the permit, on which the charge is paid. -/
structure Conduct where
  paymentDay : Nat
  deriving DecidableEq, Repr

def uredbaAct : String := "Uredba o šumama"

def naputakAct : String :=
  "Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma"

def uredbaSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := uredbaAct
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11", article }

def naputakSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := naputakAct
    gazette := "Službene novine Federacije BiH 44/10", article }

/-- The conditions both norms share: an entitled applicant to whom the permit has been issued. -/
def chargeOwed (s : Situation) : Prop :=
  s.entitledApplicant = true ∧ s.permitIssued = true

/-- Uredba čl. 38 st. 6: "Podnosilac zahtjeva obavezan je prije započinjanja radova uplatiti naknadu …",
the applicant being one st. 3 allows ("samo vlasnik, koncesionar i drugo ovlašteno lice") in the procedure
whose permit st. 2 and 5 describe. Complies: payment strictly before the day works begin. `outranks` the
Naputak only: the Naputak is issued "Temeljem članka 46. stavak 5. Uredbe o šumama" (preamble) for the
charges "propisanih Uredbom o šumama" (point 1). Added after the comparison, for the convention of MH-722 (`formalizing.md`,
"A bylaw against a bylaw issued under it"): Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine
(Službene novine Federacije BiH 35/05) čl. 66 st. 1 "u cilju omogućavanja izvršavanja zakona i drugih propisa za
koje su zaduženi", čl. 67 st. 1 "samo onda kada su za to izričito ovlašteni … i u granicama ovlaštenja". -/
def payBeforeWorks : Norm Situation Conduct :=
  { source := uredbaSrc "čl. 38 st. 6"
    enacted := 20091231
    scope := chargeOwed
    outranks := fun src => src.act = naputakAct
    deontic := .duty fun s c => c.paymentDay < s.worksStartDay }

/-- Naputak point 22: "Rok za plaćanje naknade je godinu dana od dana izdavanja rješenja o promjeni namjene
šumskog zemljišta.", for the charge of point 4 tač. d ("iz članka 38. stavak 6. Uredbe") owed by the payer of
point 20 ("vlasnik, koncesionar i druga ovlaštena osoba sukladno odredbama Uredbe o šumama"). Allows: payment
on any day of the year (at least 365 days). -/
def payWithinYear : Norm Situation Conduct :=
  { source := naputakSrc "čl. 22"
    enacted := 20100729
    scope := chargeOwed
    deontic := .permission fun _ c => c.paymentDay ≤ 365 }

/-- An owner holding a clearing permit begins the works on day 30. -/
def witness : Situation :=
  { entitledApplicant := true, permitIssued := true, worksStartDay := 30 }

/-- The Uredba's norm prevails over the Naputak's on the `superior` basis (through `outranks`), so the
Naputak's is never settled over it, whatever *posterior* says. -/
theorem superior_uredba : PrevailsBy .superior payBeforeWorks payWithinYear :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

/-- *Lex posterior* points to the Naputak: same order and rank, different acts, and it is later. -/
theorem posterior_naputak : PrevailsBy .posterior payWithinYear payBeforeWorks :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Neither norm is settled over the other. -/
theorem unsettled : ¬ Settled payBeforeWorks payWithinYear ∧ ¬ Settled payWithinYear payBeforeWorks := by
  refine ⟨?_, fun h => h.2 .superior superior_uredba⟩
  intro ⟨⟨β, hr, hp⟩, _⟩
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨hb, ha⟩ => ha hb
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior => cases hr
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- In the witness, an owner to whom the Federal Ministry has issued a clearing permit begins the works on
day 30 and pays the charge on day 200. Naputak point 22 allows payment within one year of the decision, so the
payment is timely; Uredba čl. 38 st. 6 required it before the works began, so it is late. Both acts are
bylaws of the Federation; *posterior* points to the Naputak, *superior* (the Naputak is issued under the
Uredba's čl. 46 st. 5) to the Uredba, and their scopes are the same: no reconciling rule decides it. -/
theorem conflict : GenuineConflict payWithinYear payBeforeWorks := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled.2, unsettled.1⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · exact ⟨⟨200⟩, by decide, by decide⟩

/-- Control: a payment made before the works begin is within the Naputak's year too (the permit is valid
one year, čl. 38 st. 5, so works begin within it): with works on day 30, paying on day 10 honours both. -/
theorem early_payment_honours_both :
    (10 : Nat) < witness.worksStartDay ∧ (10 : Nat) ≤ 365 := by decide

/-- Control on the priority reading: if čl. 46 st. 5 were read as a clause that the Uredba's term yields to
the Ministry's instruction, the collision would be settled for the Naputak (*express*), and no defect. -/
theorem settled_if_delegation_yields :
    Settled payWithinYear { payBeforeWorks with yields := fun src => src.act = naputakAct } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨hb, ha⟩ => ha hb
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih0632CrossCheck
