import BihLaw.Defeasible

/-!
# BIH-4261: a relative's tax data: access for the Zenica-Doboj anti-corruption Office (law on officials' property čl. 21 st. 3) vs tax secret (FBiH Zakon o Poreznoj upravi čl. 3 tač. 4, čl. 7)

Formalized in MH-3690. Same pattern and same shape as BIH-4041 (Tuzla Canton); only the cantonal law differs.

* Cantonal law (12/26) čl. 21 st. 3: 'Nadležni organi i institucije, kao i pravna lica koja raspolažu podacima koja su Uredu neophodna za izvršavanje poslova iz svoje nadležnosti, dužni su Uredu omogućiti pristup podacima kojima raspolažu, odnosno
  dostaviti traženu dokumentaciju u roku i na način na koji odredi Ured.' Čl. 11 st. 1: the declaration is made 'o finansijskom stanju i imovini, za sebe i bliske srodnike'; čl. 10 st. 1 tač. h: the yearly income; čl. 2 tač. c: the spouse is a close
  relative. Čl. 8 st. 5 and 6 tač. c: a full check, also on a random sample, compares the declaration with the data of others.
* Tax Administration law čl. 3 tač. 4: 'Porezna tajna su sve informacije ili podaci o poreznom obvezniku kojima raspolažu porezni organi, izuzev: …' (data the taxpayer declared no secret, anonymous data, published data on collection and debts). They
  'mogu se dati' to bodies that establish tax obligations and tax offences, foreign tax authorities, 'drugim licima uz pisani pristanak poreznog obveznika', and a list with the 'Vladi kantona' and the 'Skupštini kantona'.
* Čl. 7: the Tax Administration and its employees have 'obaveze i pravo da: … čuvaju porezne tajne'; they pass them on 'nadležnim organima kada postoji sumnja da je počinjen prekršaj ili krivično djelo'.

Readings taken, each an inference with its control:
* **The list is closed**: what is on no item stays a secret that čl. 7 has kept, and 'druga lica' need the taxpayer's consent (`no_collision_if_open_list`).
* **The Office is not the 'Vlada kantona'**: the cantonal law names them apart (čl. 6 st. 5: the Government makes the decree on the Office's proposal; čl. 9 st. 1 and 4: the Office reports through the Government and at its request)
  (`no_collision_if_office_is_government`). The act founding the Office is not in `corpus/`. Unlike in Tuzla, no article keeps the Government from asking about single cases, so this inference is a little weaker here.
* **'Nadležni organi' takes in the federal Tax Administration**: čl. 2 tač. d defines only 'institucija' as a body of the canton, a city or a municipality, and čl. 21 st. 3 names 'nadležni organi' beside it; čl. 8 st. 5 compares with the data of public
  legal persons 'u Bosni i Hercegovini i inostranstvu' (`no_collision_if_cantonal_bodies_only`).

Čl. 21 st. 1 has the Office collect data 'u skladu sa zakonom kojim se uređuje zaštita ličnih podataka': a reference to the data protection law, not to the tax secret, so it is no clause by which st. 3 gives way here. This law has no consent of the
official, so the same holds for the official's own tax data.

**Priority.** Tax Administration law čl. 2 st. 1: where its provisions on 'saradnja Porezne uprave sa drugim vladinim organima' or 'prava i obaveze Porezne uprave i poreznih obveznika' are 'drugačije uređene drugim zakonima u Federaciji, tada će odredbe
ovog zakona imati prioritet'. If 'zakoni u Federaciji' are the cantonal laws too, a tax official is to follow the federal law. Written as `overrides`, which the framework lets settle only norms of one legal order: a federal law that puts itself above a
cantonal one acts like *lex superior*, so the cantonal duty stands there unlawfully and the defect remains. Read instead as words by which the cantonal law gives way, the pair is settled (`settled_if_clause_reconciles`).
-/

namespace BihLaw.Findings.Bih4261

/-- A request of the Office for data on an official's close relative. -/
structure Request where
  /-- day, `YYYYMMDD` -/
  day : Nat
  /-- the relative is a 'porezni obveznik' and the Tax Administration holds the data -/
  heldTaxData : Bool
  /-- the data matter for the check of the official's property -/
  relevant : Bool
  /-- the relative agreed in writing (čl. 3 tač. 4) -/
  consent : Bool
  /-- data that are no secret: so declared by the relative, anonymous, or published (čl. 3 tač. 4) -/
  notSecret : Bool
  /-- a misdemeanour or crime is suspected (čl. 7) -/
  suspicion : Bool
  deriving Repr

/-- Conduct of the Tax Administration. -/
inductive Answer where
  | deliver
  | withhold
  deriving Repr, DecidableEq

def cantonalAct : String :=
  "Zakon o prijavljivanju i postupku provjere podataka o imovini nosilaca javnih funkcija"

def cantonalLaw : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := cantonalAct,
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26", article := "čl. 21 st. 3" }

def taxLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

/-- Cantonal law čl. 21 st. 3 (quoted above). Conditions: the body holds the data, the Office needs them for its work, the law is in force (čl. 29). Compliant: the body gives access. `federalBodies`: whether 'nadležni organi' takes in a federal administration. -/
def mustDeliver (federalBodies : Prop) : Norm Request Answer :=
  { source := cantonalLaw
    enacted := 20260606
    scope := fun s => 20260606 ≤ s.day ∧ s.heldTaxData = true ∧ s.relevant = true ∧ federalBodies
    deontic := .duty fun _ c => c = .deliver }

/-- Tax Administration law čl. 7 with 3 tač. 4 (quoted above). Condition: the Administration holds data on a taxpayer. Exceptions: data that are no secret, the taxpayer's consent, suspicion of an offence, and the recipients listed
(`listed`: whether the Office is one). Compliant: the secret is kept. `overrides`: čl. 2 st. 1 (quoted above), on 'drugi zakoni u Federaciji'. -/
def taxSecret (listed : Prop) : Norm Request Answer :=
  { source := taxLaw "čl. 7"
    scope := fun s => s.heldTaxData = true
    exceptions :=
      [{ source := taxLaw "čl. 3 tač. 4", holds := fun _ => listed },
       { source := taxLaw "čl. 3 tač. 4", holds := fun s => s.notSecret = true },
       { source := taxLaw "čl. 3 tač. 4", holds := fun s => s.consent = true },
       { source := taxLaw "čl. 7", holds := fun s => s.suspicion = true }]
    overrides := fun src => src.act = cantonalAct
    deontic := .duty fun _ c => c = .withhold }

theorem unsettled : ¬ Settled (mustDeliver True) (taxSecret False) ∧ ¬ Settled (taxSecret False) (mustDeliver True) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Every routine request for a relative's tax data without consent is a case. -/
theorem conflict_at (s : Request) (hday : 20260606 ≤ s.day) (hrel : s.relevant = true) (hheld : s.heldTaxData = true)
    (hs : s.notSecret = false) (hc : s.consent = false) (hsus : s.suspicion = false) : GenuineConflictAt (mustDeliver True) (taxSecret False) s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hday, hheld, hrel, trivial⟩, ⟨hheld, ?_⟩, fun c h => Answer.noConfusion (h.1.symm.trans h.2)⟩, unsettled⟩
  intro e he
  simp only [taxSecret, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact fun h => h
  · exact fun h => Bool.noConfusion (hs.symm.trans h)
  · exact fun h => Bool.noConfusion (hc.symm.trans h)
  · exact fun h => Bool.noConfusion (hsus.symm.trans h)

def witness : Request :=
  { day := 20270510, heldTaxData := true, relevant := true, consent := false, notSecret := false, suspicion := false }

/-- The witness in words: a municipal councillor who takes office in 2027 declares a spouse's yearly income. The declaration is drawn for a full check on a random sample (čl. 8 st. 6 tač. c), and in May 2027 the Office asks the Tax Administration
for the spouse's income tax data. Nothing is suspected and the spouse has signed nothing. The cantonal law orders access, the federal law secrecy. -/
theorem conflict : GenuineConflict (mustDeliver True) (taxSecret False) :=
  ⟨witness, conflict_at witness (by decide) rfl rfl rfl rfl rfl⟩

/-! ## Controls -/

/-- If the Office counted as the cantonal Government, or as another recipient of the list, nothing would collide. -/
theorem no_collision_if_office_is_government (s : Request) : ¬ Collide (mustDeliver True) (taxSecret True) s :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) trivial

/-- Nor if 'nadležni organi' were only the bodies of the canton. -/
theorem no_collision_if_cantonal_bodies_only (s : Request) : ¬ Collide (mustDeliver False) (taxSecret False) s :=
  fun h => h.1.1.2.2.2

/-- Nor with the relative's written consent. -/
theorem no_collision_with_consent (s : Request) (h : s.consent = true) : ¬ Collide (mustDeliver True) (taxSecret False) s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))) h

/-- Nor where an offence is suspected. -/
theorem no_collision_on_suspicion (s : Request) (h : s.suspicion = true) : ¬ Collide (mustDeliver True) (taxSecret False) s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)))) h

/-- The reading on which the list only names examples and leaves the Administration free to give the data. -/
def taxDataOpen : Norm Request Answer := { taxSecret False with deontic := .duty fun _ _ => True }

theorem no_collision_if_open_list (s : Request) : ¬ Collide (mustDeliver True) taxDataOpen s :=
  fun h => h.2.2 .deliver ⟨rfl, trivial⟩

/-- The reading on which čl. 2 st. 1 of the federal law also says how the cantonal law is meant: its duty gives way to the Tax Administration law. -/
def deliverUnlessTaxLaw : Norm Request Answer :=
  { mustDeliver True with yields := fun src => src.act = "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine" }

/-- Then the pair is settled for the tax secret. -/
theorem settled_if_clause_reconciles : Settled (taxSecret False) deliverUnlessTaxLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4261
