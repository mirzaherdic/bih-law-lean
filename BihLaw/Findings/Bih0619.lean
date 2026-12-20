import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-0619: arrears of the charge for the use of state forests: the Uredba o šumama (čl. 33, 47 st. 1) against the payment rulebook (tač. 5.8.6) — rejected on temporal scope

**The Uredba.** Uredba o šumama, a decree of the Government of the Federation (Službene novine Federacije BiH 83/09,
26/10, 33/10, 38/10, 60/11; 83/09 with 26/10, 38/10 and 60/11 applied in `corpus/`, MH-699; čl. 33 and 47 are 83/09's,
unchanged). Čl. 33 st. 1: "Korisnik državnih šuma dužan je plaćati naknadu u visini 7% od ostvarenog prihoda od drveta
računajući cijenu drveta na panju i prihoda ostvarenog od nedrvnih šumskih proizvoda, u skladu sa odredbama člana 47.
ove Uredbe." Čl. 47 st. 1: "Naknada za korištenje državnih šuma iz člana 33. ove Uredbe obračunava se od prihoda od
drveta … i uplaćuje se u sljedećim iznosima: a) 1,0 % na poseban račun Budžeta Federacije; b) 1,0 % na poseban račun
budžeta Kantona; c) 5,0 % na namjenski račun općine na čijoj teritoriji se ostvaruje prihod."

**The rulebook.** The Federal Ministry of Finance's Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda
u Federaciji Bosne i Hercegovine (54/20 … 84/26, the Tax Administration's unofficial consolidation to 84/26 in
`corpus/`, MH-688, MH-691). Tač. 5.8.1: "Zaostali prihodi od naknada za šume uključuju reprogramirane obaveze, obaveze u
postupku prinudne naplate i obaveze utvrđene u inspekcijskom nadzoru, koje su se obračunavale u skladu sa Zakonom o
šumama … i Uredbom o šumama …". Tač. 5.8.2 rbr. 4: "Naknada za korištenje državnih šuma 722454". Tač. 5.8.6: "Prihod iz
tačke 5.8.2. rbr. 4. ovog pravilnika uplaćuje se 1% iznosa na račun budžeta Federacije, 1% iznosa na račun budžeta
kantona prema sjedištu obveznika i 5% iznosa na račun budžeta jedinica lokalne samouprave."

**The collision, read without dates** (`collide`). Read as MH-699 read them: the Uredba's 1,0 + 1,0 + 5,0 are points of
the revenue from wood, the base of the 7% (čl. 47 st. 1 'obračunava se od prihoda'), so they add up to the charge; the
rulebook's 1% + 1% + 5% are of 'iznosa', the amount paid, as 'iznosa' is in tač. 5.8.3 (20% + 80%) and 5.8.5 (40% +
60%). Of a charge of 7.000 KM (100.000 KM of revenue) the Uredba sends 1.000 KM to the Federation, the rulebook 70 KM:
one payment cannot do both.

**Why it is no conflict: the two never govern the same payment** (`not_genuine`). Both norms say how the charge "uplaćuje
se": they govern the payment, and the day of the payment is what places it under one or the other (`time`,
`docs/method/temporal.md`).
* The Uredba applied from 31. 12. 2009 (published 30. 12. 2009, in force "narednog dana od dana objavljivanja", čl.
  62). Its čl. 61 ("Ova Uredba će se primjenjivati do donošenja Zakona o šumama u Parlamentu Federacije …") set no
  end that came. The Constitutional Court of the Federation, judgment U-28/10 of 23. 3. 2011 (34/11 of 6. 6. 2011; read
  as recorded in the Uredba's `meta.json` notes and `corpus/sources/fbih.md`, MH-699, and on the Court's page again
  for MH-704), held the Government had no constitutional or statutory basis to regulate forestry by decree and allowed
  it for a transitional period only: point 2, "daje se mogućnost, kao prijelazno rješenje, rok od šest mjeseci od dana
  objavljivanja ove presude u "Službenim novinama Federacije BiH" da se zakonom uredi materija koja je regulirana
  osporenom uredbom. U ostavljenom periodu može se primjenjivati Uredba o šumama." Six months from 6. 6. 2011 end on
  6. 12. 2011; the first day the Uredba no longer applied is taken as 7. 12. 2011, the latest any count of those six
  months gives (the Court counted the Zakon o šumama's six months from 27. 5. 2009 as ending 's danom 27.11.2009').
  Nothing below depends on the exact day: any day before 8. 8. 2020 gives the same result.
* No clause keeps the Uredba for payments after its end. Its own transitional article keeps the **law** it replaced
  for procedures begun under it (čl. 60 st. 1, "Postupci koji su započeti do dana prestanka primjene Zakona o šumama …
  rješavaće se u skladu sa odredbama tog Zakona"), and says nothing of itself; the judgment allows it only "u
  ostavljenom periodu"; the rulebook names the Uredba only for how the arrears "su se obračunavale" (tač. 5.8.1, past)
  and sets their payment itself, while where it keeps an old act's split it says so (tač. 5.8.8, "uplaćuje se prema
  Zakonu o šumama", for rbr. 10 to 15, the charges of the law, not rbr. 4). So `carryover = []`.
* The rulebook applied from 8. 8. 2020 (published 7. 8. 2020, in force "narednog dana od dana objavljivanja", tač.
  13.3); tač. 5.8.6 cannot apply earlier than the act that contains it, so its window, whichever amendment last gave
  it its words, starts no earlier. The validity below uses the act's day, the earliest possible.

So the Uredba's payment rule governs payments until 6. 12. 2011 and the rulebook's from 8. 8. 2020: no day is a day of
both, whatever the two say (`not_genuine_of_endsBefore`). The reading MH-699 left open, that the Uredba's split is part
of the charge and so follows its arrears after the Uredba's end, would need a carry-over clause the texts do not give
(and would apply a decree the Court found without basis outside the period it allowed). What is left is the rulebook's
point alone (1% + 1% + 5% of the amount paid leaves 93% with no account), a possible `gap` filed as MH-709.

Modelling choices.
* **Amounts** in fening. The canton and the municipality are not told apart by identity (the Uredba's 'Kantona' and the
  municipality where the revenue is earned against the canton of the payer's seat and 'jedinica lokalne samouprave'):
  the finding does not rest on them, and the shares alone collide.
* **Priority data.** Both are `.bylaw` in `Rank`; nothing below uses priority, since disjoint windows exclude a
  collision before any priority rule is asked (the theorem holds for any priority data).
-/

namespace BihLaw.Findings.Bih0619

open BihLaw

/-- One payment of the charge for the use of state forests, as the two texts see it. -/
structure Payment where
  /-- The payer is the user of state forests: "Korisnik državnih šuma" (čl. 33 st. 1). -/
  stateForestUser : Bool
  /-- The payment is of the charge for the use of state forests of čl. 33 ("Naknada za korištenje državnih šuma iz
  člana 33. ove Uredbe", čl. 47 st. 1). -/
  useCharge : Bool
  /-- It is paid as arrears of kind 722454 (tač. 5.8.2 rbr. 4): a reprogrammed obligation, one in enforced collection
  or one established in inspection, assessed under the Uredba (tač. 5.8.1). -/
  arrears722454 : Bool
  /-- The revenue from wood (stumpage price) and non-wood forest products the charge was assessed on, in fening. -/
  revenue : Nat
  /-- The amount of the charge paid ('iznos'), in fening. -/
  amount : Nat
  /-- The day of the payment: the date that places it under one text or the other. -/
  paidOn : Date

/-- Where the payment goes, in fening. -/
structure Split where
  federation : Nat
  canton : Nat
  municipality : Nat

def uredbaSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o šumama",
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26",
    article }

/-- Uredba čl. 47 st. 1 with čl. 33 st. 1: "Naknada za korištenje državnih šuma iz člana 33. ove Uredbe obračunava se od
prihoda od drveta … i uplaćuje se u sljedećim iznosima: a) 1,0 % na poseban račun Budžeta Federacije; b) 1,0 % na
poseban račun budžeta Kantona; c) 5,0 % na namjenski račun općine na čijoj teritoriji se ostvaruje prihod."; čl. 33 st.
1: "Korisnik državnih šuma dužan je plaćati naknadu u visini 7% od ostvarenog prihoda od drveta …".

Conditions encoded: the user of state forests pays the charge of čl. 33, which is 7% of its revenue from wood and
non-wood products. Compliant: 1% of that revenue to the Federation, 1% to the canton, 5% to the municipality. No
exception to čl. 33 or 47 is written elsewhere in the Uredba (čl. 48 st. 3 exempts the users of state forests from the
other charge, not from this one). -/
def uredba : Norm Payment Split :=
  { source := uredbaSrc "čl. 47 st. 1",
    enacted := 20091231,
    scope := fun s => s.stateForestUser = true ∧ s.useCharge = true ∧ 100 * s.amount = 7 * s.revenue,
    deontic := .duty fun s c =>
      100 * c.federation = s.revenue ∧ 100 * c.canton = s.revenue ∧ 100 * c.municipality = 5 * s.revenue }

/-- Rulebook tač. 5.8.6 with tač. 5.8.1 and 5.8.2 rbr. 4: "Prihod iz tačke 5.8.2. rbr. 4. ovog pravilnika uplaćuje se
1% iznosa na račun budžeta Federacije, 1% iznosa na račun budžeta kantona prema sjedištu obveznika i 5% iznosa na račun
budžeta jedinica lokalne samouprave."

Conditions encoded: a payment of the arrears of kind 722454. Compliant: 1%, 1% and 5% of the amount paid ('iznosa', read
as in tač. 5.8.3 and 5.8.5). -/
def rulebook : Norm Payment Split :=
  { source := rulebookSrc "čl. 5.8 st. 6",
    enacted := 20200808,
    scope := fun s => s.arrears722454 = true,
    deontic := .duty fun s c =>
      100 * c.federation = s.amount ∧ 100 * c.canton = s.amount ∧ 100 * c.municipality = 5 * s.amount }

/-- The witness: the cantonal forest company pays today (1. 12. 2026), as kind 722454, arrears established in
inspection of the charge on 100.000 KM of revenue from wood earned in 2010: 7.000 KM. -/
def witness : Payment :=
  { stateForestUser := true, useCharge := true, arrears722454 := true,
    revenue := 10000000, amount := 700000, paidOn := ⟨2026, 12, 1⟩ }

/-- **Read without dates, the two collide**: the Federation's account receives 1.000 KM under the Uredba and 70 KM
under the rulebook. This is the collision MH-699 recorded; `not_genuine` shows the dates remove it. -/
theorem collide : Collide uredba rulebook witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨⟨h1, _⟩, ⟨h2, _⟩⟩
  simp only [witness] at h1 h2
  omega

/-! ## Dates -/

def uredbaPublished : Date := ⟨2009, 12, 30⟩
def uredbaStart : Date := ⟨2009, 12, 31⟩
/-- The first day the Uredba no longer applied (the latest count of judgment U-28/10, point 2). -/
def uredbaEnd : Date := ⟨2011, 12, 7⟩
def rulebookPublished : Date := ⟨2020, 8, 7⟩
def rulebookStart : Date := ⟨2020, 8, 8⟩

theorem dates_valid :
    uredbaPublished.Valid ∧ uredbaStart.Valid ∧ uredbaEnd.Valid ∧ rulebookPublished.Valid ∧ rulebookStart.Valid ∧
      uredbaPublished.addDays 1 = uredbaStart ∧ rulebookPublished.addDays 1 = rulebookStart := by
  decide

/-- The Uredba's dates: published in 83/09 (30. 12. 2009), in force and applied "narednog dana" (čl. 62), applied
for the last time in the period judgment U-28/10 left it. -/
def uredbaValidity (S : Type) : Validity S :=
  { published := .known (⟨2009, 12, 30⟩ : Date)
      (.gazette "83/09" "the act list of Službene novine Federacije BiH 83/09 [30.12.2009.] (meta.json published, MH-699)"),
    inForce := .known (⟨2009, 12, 31⟩ : Date)
      (.reckoned "the publication day plus one" "čl. 62"
        "Ova Uredba stupa na snagu narednog dana od dana objavljivanja u \"Službenim novinama Federacije BiH\"."),
    appliesFrom := .known (⟨2009, 12, 31⟩ : Date)
      (.reckoned "the publication day plus one (no other day of application)" "čl. 62"
        "Ova Uredba stupa na snagu narednog dana od dana objavljivanja u \"Službenim novinama Federacije BiH\"."),
    ends := .known (⟨2011, 12, 7⟩ : Date)
      (.reckoned "six months from the publication of the judgment in 34/11 (6. 6. 2011): the period ends on 6. 12. 2011; 7. 12. 2011 is the latest first day without application any count gives"
        "Presuda Ustavnog suda Federacije BiH U-28/10 (34/11), tač. 2 izreke"
        "daje se mogućnost, kao prijelazno rješenje, rok od šest mjeseci od dana objavljivanja ove presude u \"Službenim novinama Federacije BiH\" da se zakonom uredi materija koja je regulirana osporenom uredbom. U ostavljenom periodu može se primjenjivati Uredba o šumama.") }

/-- The rulebook's dates: published in 54/20 (7. 8. 2020), in force "narednog dana" (tač. 13.3), not repealed. -/
def rulebookValidity (S : Type) : Validity S :=
  { published := .known (⟨2020, 8, 7⟩ : Date)
      (.gazette "54/20" "the act list of Službene novine FBiH 54/20 [7.8.2020.] (meta.json published, MH-688)"),
    inForce := .known (⟨2020, 8, 8⟩ : Date)
      (.reckoned "the publication day plus one" "tač. 13.3"
        "Ovaj Pravilnik stupa na snagu narednog dana od dana objavljivanja u \"Službenim novinama Federacije BiH\"."),
    appliesFrom := .known (⟨2020, 8, 8⟩ : Date)
      (.reckoned "the publication day plus one: the act's first day; a point an amendment later worded applies no earlier" "tač. 13.3"
        "Ovaj Pravilnik stupa na snagu narednog dana od dana objavljivanja u \"Službenim novinama Federacije BiH\"."),
    ends := .unrepealed
      "the Tax Administration's list of 54/20 and its 25 amending rulebooks to 84/26 (pufbih.ba, read 2026-12-19, MH-688)" }

theorem uredba_wellFormed (S : Type) : (uredbaValidity S).wellFormed = true := rfl
theorem uredba_not_retroactive (S : Type) : (uredbaValidity S).retroactive = false := rfl
theorem rulebook_wellFormed (S : Type) : (rulebookValidity S).wellFormed = true := rfl
theorem rulebook_not_retroactive (S : Type) : (rulebookValidity S).retroactive = false := rfl

/-- The Uredba, dated: it governs a payment made in its window; no clause keeps it after its end. -/
def uredbaTime : Temporal Payment :=
  { validity := uredbaValidity Payment, source := uredbaSrc "čl. 62", time := fun s => s.paidOn, carryover := [] }

/-- The rulebook, dated by the day of the payment. -/
def rulebookTime : Temporal Payment :=
  { validity := rulebookValidity Payment, source := rulebookSrc "čl. 13 st. 3", time := fun s => s.paidOn }

theorem endsBefore : (uredbaValidity Payment).EndsBefore (rulebookValidity Payment) :=
  ⟨uredbaEnd, rulebookStart, rfl, rfl, by decide⟩

/-- **Rejected on temporal scope.** The Uredba's payment rule, which applied until 6. 12. 2011 and is kept for no later
payment, and the rulebook's tač. 5.8.6, which applies from 8. 8. 2020, read on the same day (the day of the payment),
are in no genuine conflict, in either order, whatever they say. -/
theorem not_genuine :
    ¬ GenuineConflict (uredba.dated uredbaTime) (rulebook.dated rulebookTime) ∧
      ¬ GenuineConflict (rulebook.dated rulebookTime) (uredba.dated uredbaTime) :=
  not_genuine_of_endsBefore endsBefore (fun _ => rfl) rfl

/-- In the witness (a payment made in 2026) the rulebook governs and the Uredba does not. -/
theorem witness_governed_by_rulebook_only :
    (rulebook.dated rulebookTime).applies witness ∧ ¬ (uredba.dated uredbaTime).applies witness := by
  refine ⟨Norm.dated_applies.2 ⟨collide.2.1, ?_⟩, fun h => ?_⟩
  · show rulebookStart ≤ witness.paidOn ∧ (True ∨ _)
    exact ⟨by decide, Or.inl trivial⟩
  · obtain ⟨_, _, hu | ⟨_, he, _⟩⟩ := Norm.dated_applies.1 h
    · have : witness.paidOn < uredbaEnd := hu
      exact absurd this (by decide)
    · cases he

/-- Control: in the Uredba's window (a quarterly payment of 15. 4. 2010) the Uredba governs and the rulebook does not
yet; there is no day of both. -/
theorem in_uredba_window (s : Payment) (hs : uredba.scope s) (hd : s.paidOn = ⟨2010, 4, 15⟩) :
    (uredba.dated uredbaTime).applies s ∧ ¬ (rulebook.dated rulebookTime).applies s := by
  refine ⟨Norm.dated_applies.2 ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩, fun h => ?_⟩
  · show uredbaStart ≤ s.paidOn ∧ (s.paidOn < uredbaEnd ∨ _)
    rw [hd]; exact ⟨by decide, Or.inl (by decide)⟩
  · obtain ⟨_, hr, _⟩ := Norm.dated_applies.1 h
    have : rulebookStart ≤ s.paidOn := hr
    rw [hd] at this
    exact absurd this (by decide)

end BihLaw.Findings.Bih0619
