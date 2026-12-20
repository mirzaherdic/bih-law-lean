import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Patterns.Numeric
import BihLaw.Findings.Bih0619

/-!
# BIH-0632: the charge for changing the purpose of forest land: 'prije započinjanja radova' (Uredba o šumama čl. 38 st. 6) against 'godinu dana od dana izdavanja rješenja o promjeni namjene šumskog zemljišta' (Naputak 44/10 point 22)

**The Uredba.** Uredba o šumama (Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11; 83/09 with 26/10,
38/10 and 60/11 applied in `corpus/`, no official consolidated text; 33/10 not found and not applied), a decree of the
Government of the Federation. Čl. 38 is 83/09's, unchanged; čl. 46 st. 5 was added by 26/10.
* čl. 38 st. 1: "Krčenje šuma je zabranjeno izuzev ako se radi o izgradnji objekata planiranih važećim planom
  prostornog uređenja u slučajevima kada se time postižu veće trajne koristi i ako neće biti štetnih posljedica za
  okoliš."
* st. 2: "Dozvolu za krčenje šuma donosi Federalno ministarstvo, uz prethodnu saglasnost kantonalnog ministarstva i
  mišljenja Federalne uprave."
* st. 3: "Zahtjev za krčenje šuma može podnijeti samo vlasnik, koncesionar i drugo ovlašteno lice u skladu sa
  odredbama ove Uredbe …"
* st. 5: "Dozvola za promjenu namjene šumskog zemljišta važi godinu dana od dana njenog izdavanja."
* st. 6: "Podnosilac zahtjeva obavezan je prije započinjanja radova uplatiti naknadu čija vrijednost se određuje u
  visini troškova podizanja i održavanja novih šuma na površini koja ne može biti manja od površine kojoj se mijenja
  namjena i tržišnoj vrijednosti drveta koja se dobije sječom."
* čl. 46 st. 5: "Način obračunavanja, rokovi i postupak plaćanja naknada propisanih ovom Uredbom vrši se u skladu sa
  uputstvom Federalnog ministarstva."

**The Naputak.** Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma
(Službene novine Federacije BiH 44/10; the Ministry's retyped Croatian copy, not the gazette page; its points are
stored and cited as 'čl. N'). Preamble: "Temeljem članka 46. stavak 5. Uredbe o šumama … federalni ministar
poljoprivrede, vodoprivrede i šumarstva, donosi". Point 4 tač. d lists "naknada u postupku promjene namjene šuma i
šumskog zemljišta (krčenje šume) iz članka 38. stavak 6. Uredbe"; point 20: "Obveznik uplate naknade u postupku
promjene namjene šuma i šumskog zemljišta (krčenje šume) je vlasnik, koncesionar i druga ovlaštena osoba sukladno
odredbama Uredbe o šumama."; point 22: "Rok za plaćanje naknade je godinu dana od dana izdavanja rješenja o promjeni
namjene šumskog zemljišta."

**The collision.** An owner receives the permit on 1. 9. 2010, begins the building works on 1. 10. 2010 (day 30 after
the permit) and pays the charge on 1. 6. 2011 (day 273). Under point 22 the payment is within the year and timely;
under čl. 38 st. 6 it is late, the works having begun before it.

Modelling choices.
* **Situation**: one permit for the clearing / change of purpose of forest land (čl. 38 st. 2 and 5; the Naputak's
  'rješenje o promjeni namjene šumskog zemljišta' is read as that permit, the only decision on the change of purpose
  the Uredba knows), issued to an applicant of čl. 38 st. 3 (the Naputak's payers of point 20 are the same persons),
  and the day the works begin, counted in calendar days after the day of issue (the day of issue is day 0). Works
  begun under the permit begin while it is valid (st. 5); the model does not need that bound.
* **Conduct**: the day the charge is paid, counted the same way.
* **čl. 38 st. 6** is a duty with a ceiling: paying on the day the works begin is read as compliant (paid, then
  begun), the reading most favourable to the payer; the witness pays months after that day.
* **Point 22** gives a time limit; as for BIH-0571's rulebook time limit, a time limit allows paying up to its last
  day (`mayUpTo`). 'godinu dana od dana izdavanja' ends on the same calendar date a year later (day 365 or 366,
  the day of issue not counted); `365` is within the year in every year, so the permission modelled is no wider
  than the text's.
* The lessees and holders of easements who pay the same charge 'bez provođenja procedure za krčenje šume' (čl. 40
  st. 4, 41 st. 4) have no 'prije započinjanja radova' and are outside the model (`applicant` is false for them; they
  are left out of both norms alike).
* **Dates.** The Uredba's dates are BIH-0619's (`BihLaw.Findings.Bih0619.uredbaValidity`: applied from 31. 12. 2009,
  for the last time six months after judgment U-28/10 was published in 34/11 of 6. 6. 2011). The Naputak applied from
  29. 7. 2010 ("Ovaj Naputak stupa na snagu narednog dana od dana objavljivanja", point 54; 44/10 of 28. 7. 2010); no
  act repealing it was found (the gazette's act lists 2010-2026, MH-705). A permit is placed by the day of its issue;
  the whole year after the witness's permit (to 1. 9. 2011) lies in both windows under any count of the Uredba's end.
  Čl. 38 and point 22 have one text over that window.
* **Priority.** Both are `.bylaw` in `Rank`, which has one level for all bylaws, of one legal order and different
  acts. *Lex posterior* would point to the Naputak (in force 29. 7. 2010, after the Uredba's 31. 12. 2009), and with
  equal conditions nothing would point back: the framework would read a minister's instruction as repealing the
  Government's decree it executes (`settled_without_hierarchy`). The Zakon o organizaciji organa uprave u Federaciji
  Bosne i Hercegovine (Službene novine Federacije BiH 35/05) says otherwise: čl. 66 st. 1 "Federalni i kantonalni
  organi uprave i samostalne upravne organizacije mogu donositi podzakonske propise iz svoje nadležnosti u cilju
  omogućavanja izvršavanja zakona i drugih propisa za koje su zaduženi."; čl. 67 st. 1 "… mogu donositi podzakonske
  propise samo onda kada su za to izričito ovlašteni zakonom i u granicama ovlaštenja datih u tom zakonu." The
  instruction is made to execute the decree, under its čl. 46 st. 5 (the preamble), and only within that
  authorisation. That priority of the decree over the instruction issued under it is given as the Uredba norm's
  `outranks` (the instruction's act), the framework's field for a priority a higher rule gives one norm over another
  where `Rank` cannot express it; *lex superior* then points to the Uredba and does not settle (subordinate
  illegality), while *lex posterior* still points to the Naputak: neither is settled.
* **Čl. 46 st. 5** ('rokovi … plaćanja … u skladu sa uputstvom') is read as the authorisation, not as a clause by
  which the decree's own time yields to the instruction: it says the instruction sets the time limits, not that the
  decree's are 'ako uputstvom nije drugačije određeno', and the Uredba leaves most charges without a time (čl. 30
  st. 2, 37 st. 3, 40 st. 3, 41 st. 3) or gives only the rhythm (čl. 47 st. 2, 48 st. 2), which the instruction
  fills in. `yields` is left unset. Read as a yielding clause, the pair is settled for the Naputak:
  `settled_if_article_46_yields`.
* **The outer-limit reading** of point 22 (pay before the works, and in any case within a year) makes it a second
  ceiling, which never clashes with a duty: `no_collision_on_outer_limit_reading`. The finding rests on reading the
  time limit as allowing payment up to its end.
-/

namespace BihLaw.Findings.Bih0632

open BihLaw BihLaw.Patterns

/-- One permit for the change of purpose of forest land. -/
structure Permit where
  /-- The permit was applied for by "vlasnik, koncesionar i drugo ovlašteno lice" under čl. 38 st. 3 (the Naputak's
  point 20 names the same payers), for the clearing / change of purpose of forest land (čl. 38 st. 1-3); not the
  lessee or easement holder of čl. 40 st. 4, 41 st. 4. -/
  applicant : Bool
  /-- The Federal Ministry issued the permit ("Dozvolu za krčenje šuma donosi Federalno ministarstvo", st. 2;
  "Dozvola za promjenu namjene šumskog zemljišta", st. 5; the Naputak's 'rješenje o promjeni namjene'). -/
  issued : Bool
  /-- The day of issue. -/
  issuedOn : Date
  /-- The day the works begin, in calendar days after the day of issue. -/
  worksStart : Nat

def uredbaSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o šumama",
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11", article }

def naputakAct : String :=
  "Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma"

def naputakSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := naputakAct,
    gazette := "Službene novine Federacije BiH 44/10", article }

/-- The conditions both norms share: a permit applied for by a person of čl. 38 st. 3 and issued. -/
def permitted (s : Permit) : Prop := s.applicant = true ∧ s.issued = true

/-- Uredba čl. 38 st. 6 (quoted above): "Podnosilac zahtjeva obavezan je prije započinjanja radova uplatiti
naknadu …".

Conditions encoded: the applicant of čl. 38 st. 3 ('Podnosilac zahtjeva'), whose permit was issued (the charge is for
the change of purpose the permit allows, st. 1-2, 5). No exception is written elsewhere (čl. 39 st. 4 exempts a
municipality from the charge for expropriation, not from this one). Compliant: paying on or before the day the works
begin.

Priority: the Naputak was issued under čl. 46 st. 5 to execute the Uredba and only within that authorisation (its
preamble; Zakon o organizaciji organa uprave u FBiH 35/05 čl. 66 st. 1, 67 st. 1, quoted in the module doc):
`outranks` the instruction's act. -/
def uredba : Norm Permit (Qty .calendarDay) :=
  { source := uredbaSrc "čl. 38 st. 6",
    enacted := 20091231,
    scope := permitted,
    outranks := fun src => src.act = naputakAct,
    deontic := atMost fun s => days s.worksStart }

/-- Naputak point 22 (stored as čl. 22): "Rok za plaćanje naknade je godinu dana od dana izdavanja rješenja o
promjeni namjene šumskog zemljišta.", with point 20 (the payer: "vlasnik, koncesionar i druga ovlaštena osoba sukladno
odredbama Uredbe o šumama") and point 4 tač. d (the charge of čl. 38 st. 6).

Conditions encoded: the payer of point 20, the permit (the 'rješenje') issued. Allowed: paying on or before day 365
after the day of issue. -/
def naputak : Norm Permit (Qty .calendarDay) :=
  { source := naputakSrc "čl. 22",
    enacted := 20100729,
    scope := permitted,
    deontic := mayUpTo fun _ => days 365 }

/-! ## Dates -/

def naputakPublished : Date := ⟨2010, 7, 28⟩
def naputakStart : Date := ⟨2010, 7, 29⟩

theorem naputak_dates : naputakPublished.Valid ∧ naputakStart.Valid ∧ naputakPublished.addDays 1 = naputakStart := by
  decide

/-- The Naputak's dates: published in 44/10 (28. 7. 2010), in force and applied "narednog dana" (point 54), no
repealing act found. -/
def naputakValidity (S : Type) : Validity S :=
  { published := .known naputakPublished
      (.gazette "44/10" "the act list of Službene novine Federacije BiH 44/10 [28.7.2010.] (meta.json published, MH-705)"),
    inForce := .known (⟨2010, 7, 29⟩ : Date)
      (.reckoned "the publication day plus one" "čl. 54"
        "Ovaj Naputak stupa na snagu narednog dana od dana objavljivanja u \"Službenim novinama Federacije BiH\"."),
    appliesFrom := .known (⟨2010, 7, 29⟩ : Date)
      (.reckoned "the publication day plus one (no other day of application)" "čl. 54"
        "Ovaj Naputak stupa na snagu narednog dana od dana objavljivanja u \"Službenim novinama Federacije BiH\"."),
    ends := .unrepealed
      "the act lists of Službene novine Federacije BiH 2010-2026 (gazette_toc.py, MH-705): no act amending or repealing it; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 unchecked" }

theorem naputak_wellFormed (S : Type) : (naputakValidity S).wellFormed = true := rfl
theorem naputak_not_retroactive (S : Type) : (naputakValidity S).retroactive = false := rfl

/-- The Uredba, dated by the day the permit was issued (BIH-0619's dates). -/
def uredbaTime : Temporal Permit :=
  { validity := Bih0619.uredbaValidity Permit, source := uredbaSrc "čl. 62", time := fun s => s.issuedOn }

/-- The Naputak, dated by the same day. -/
def naputakTime : Temporal Permit :=
  { validity := naputakValidity Permit, source := naputakSrc "čl. 54", time := fun s => s.issuedOn }

/-! ## The conflict -/

/-- The witness: a permit issued on 1. 9. 2010; the works begin on 1. 10. 2010, day 30. -/
def witness : Permit :=
  { applicant := true, issued := true, issuedOn := ⟨2010, 9, 1⟩, worksStart := 30 }

/- In dates: 1. 9. 2010 plus 30 days is 1. 10. 2010 (the works), plus 273 days 1. 6. 2011 (the payment), plus 365
days 1. 9. 2011 (the end of point 22's year): all before 6. 12. 2011, the earliest count of the Uredba's end. -/

theorem collide : Collide naputak uredba witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨days 273, by decide, by decide⟩⟩

/-- *Lex superior* (the decree over the instruction issued under it) points to the Uredba. -/
theorem superior : PrevailsBy .superior uredba naputak :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

/-- *Lex posterior* points to the Naputak: same order and rank, different acts, later. -/
theorem posterior : PrevailsBy .posterior naputak uredba :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Neither is settled: the Uredba prevails by no reconciling rule (equal conditions, earlier, no express clause),
and the Naputak cannot be settled while *lex superior* points to the Uredba. -/
theorem unsettled : ¬ Settled naputak uredba ∧ ¬ Settled uredba naputak := by
  refine ⟨fun h => h.2 .superior superior, ?_⟩
  rintro ⟨⟨β, hr, hp⟩, _⟩
  cases β with
  | specialis => obtain ⟨_, _, _, t, hb, ha⟩ := hp; exact ha hb
  | posterior => obtain ⟨_, _, _, _, h⟩ := hp; exact absurd h (by decide)
  | superior => cases hr
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

theorem governs_both : uredbaTime.Governs witness ∧ naputakTime.Governs witness := by
  refine ⟨⟨?_, Or.inl ?_⟩, ⟨?_, Or.inl trivial⟩⟩
  · show (⟨2009, 12, 31⟩ : Date) ≤ witness.issuedOn; decide
  · show witness.issuedOn < (⟨2011, 12, 7⟩ : Date); decide
  · show naputakStart ≤ witness.issuedOn; decide

/-- The witness in words: an owner applies for and on 1. 9. 2010 receives the Federal Ministry's permit to clear a
forest plot for a building the spatial plan provides for. The works begin on 1. 10. 2010; the owner pays the charge
on 1. 6. 2011. Point 22 allows payment until 1. 9. 2011, so the payment is timely under the instruction; čl. 38 st. 6
required it before the works began, so it is late under the decree. Both govern (the permit was issued while both
applied). The instruction was issued under the decree and within its authorisation, so *lex superior* names the
Uredba and does not settle; *lex posterior* (the later instruction) points the other way: no reconciling rule
decides, and point 22 is unlawful where it allows what čl. 38 st. 6 forbids. -/
theorem conflict : GenuineConflict (naputak.dated naputakTime) (uredba.dated uredbaTime) :=
  ⟨witness, (genuineAt_dated _ _ _ _ _).2 ⟨⟨collide, unsettled⟩, governs_both.2, governs_both.1⟩⟩

/-- Not only the witness: every applicant who begins the works before day 365 and pays after they began, by day 365,
pays in time under point 22 and late under čl. 38 st. 6. -/
theorem collide_whenever_works_begin_within_the_year (s : Permit) (hs : permitted s) (hw : s.worksStart < 365) :
    Collide naputak uredba s :=
  ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs,
    ⟨days 365, Nat.le_refl _, fun h => absurd (show 365 ≤ s.worksStart from h) (by omega)⟩⟩

/-! ## The readings that remove the conflict -/

/-- Without the decree's priority over the instruction (both `.bylaw`, `outranks` unset), *lex posterior* settles
the pair for the later Naputak: the framework would let a minister's instruction displace the decree it executes.
The finding rests on the priority of Zakon o organizaciji organa uprave čl. 66 st. 1, 67 st. 1. -/
theorem settled_without_hierarchy : Settled naputak { uredba with outranks := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => obtain ⟨_, _, _, t, hb, ha⟩ := hp; exact ha hb
  | posterior => obtain ⟨_, _, _, _, h⟩ := hp; exact absurd h (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, hr, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases hr
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Read as a clause by which the decree's payment times yield to the instruction ('rokovi … plaćanja … u skladu sa
uputstvom', čl. 46 st. 5), the pair is settled for the Naputak (an express clause; it also stops *lex superior*). -/
theorem settled_if_article_46_yields :
    Settled naputak { uredba with yields := fun src => src.act = naputakAct } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => obtain ⟨_, _, _, t, hb, ha⟩ := hp; exact ha hb
  | posterior => obtain ⟨_, _, _, _, h⟩ := hp; exact absurd h (by decide)
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Point 22 read as an outer limit: a duty to pay by day 365 (in addition to čl. 38 st. 6). -/
def naputakOuterLimit : Norm Permit (Qty .calendarDay) :=
  { naputak with deontic := atMost fun _ => days 365 }

/-- On that reading two ceilings never clash: paying before the works begin, and by day 365, honours both. -/
theorem no_collision_on_outer_limit_reading (s : Permit) : ¬ Collide naputakOuterLimit uredba s :=
  fun ⟨_, _, h⟩ => not_clash_atMost_atMost _ _ s h

end BihLaw.Findings.Bih0632
