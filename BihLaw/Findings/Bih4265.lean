import BihLaw.Defeasible

/-!
# BIH-4265: a relative's tax data: must be given to the Posavina anti-corruption Office (decree 15/26 čl. 16 st. 2) vs tax secret (FBiH Zakon o Poreznoj upravi čl. 3 tač. 4, čl. 7)

Formalized in MH-3691.

* Decree čl. 16 st. 2: 'U cilju izvršenja kontrole, ovlaštena osoba Ureda će se obratiti nadležnim institucijama … Sva tijela dužna su u roku i na način koji odredi Ured, dostaviti tražene podatke i obavještenja relevantna za kontrole imovine
  nositelja javnih funkcija.' The law itself (10/26) čl. 19 st. 3 gives the Office the power to ask, and čl. 8 st. 3 has it ask for a relative's data of its own motion where the official cannot get them. Applied from 1. 1. 2027 (čl. 25).
* Tax Administration law čl. 3 tač. 4: 'Porezna tajna su sve informacije ili podaci o poreznom obvezniku kojima raspolažu porezni organi, izuzev: …' (data the taxpayer declared no secret, anonymous data, published data on collection and debts). They
  'mogu se dati' to bodies that establish tax obligations and tax offences, foreign tax authorities, 'drugim licima uz pisani pristanak poreznog obveznika', and a list with the 'Vladi kantona' and the 'Skupštini kantona'.
* Čl. 7: the Tax Administration and its employees have 'obaveze i pravo da: … čuvaju porezne tajne'; they pass them on 'nadležnim organima kada postoji sumnja da je počinjen prekršaj ili krivično djelo'.

Readings taken, each an inference with its control:
* **The list is closed**: what is on no item stays a secret that čl. 7 has kept, and 'druga lica' need the taxpayer's consent (`no_collision_if_open_list`).
* **The Office is not the 'Vlada kantona'**: law 10/26 names them apart (čl. 5, 7 st. 1), and čl. 7 st. 2 forbids the Government 'tražiti informacije o pojedinačnim slučajevima' (`no_collision_if_office_is_government`). The act founding the Office is not in `corpus/`.
* **'Sva tijela' takes in the federal Tax Administration**: the words have no limit (`no_collision_if_cantonal_bodies_only`).
-/

namespace BihLaw.Findings.Bih4265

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

def decree : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw,
    act := "Uredba o uspostavljanju i vođenju Registra osobnih podataka o imovini i postupku provjere imovine nositelja javnih funkcija u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 15/26", article := "čl. 16 st. 2" }

def taxLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

/-- Decree čl. 16 st. 2 (quoted above). Conditions: the Office asked, the data matter for the check, the decree applies. Compliant: the body delivers them. `federalBodies`: whether 'sva tijela' takes in a federal administration. -/
def mustDeliver (federalBodies : Prop) : Norm Request Answer :=
  { source := decree
    enacted := 20261203
    scope := fun s => 20270101 ≤ s.day ∧ s.relevant = true ∧ federalBodies
    deontic := .duty fun _ c => c = .deliver }

/-- Tax Administration law čl. 7 with 3 tač. 4 (quoted above). Condition: the Administration holds data on a taxpayer. Exceptions: data that are no secret, the taxpayer's consent, suspicion of an offence, and the recipients listed
(`listed`: whether the Office is one). Compliant: the secret is kept. -/
def taxSecret (listed : Prop) : Norm Request Answer :=
  { source := taxLaw "čl. 7"
    scope := fun s => s.heldTaxData = true
    exceptions :=
      [{ source := taxLaw "čl. 3 tač. 4", holds := fun _ => listed },
       { source := taxLaw "čl. 3 tač. 4", holds := fun s => s.notSecret = true },
       { source := taxLaw "čl. 3 tač. 4", holds := fun s => s.consent = true },
       { source := taxLaw "čl. 7", holds := fun s => s.suspicion = true }]
    deontic := .duty fun _ c => c = .withhold }

theorem unsettled : ¬ Settled (mustDeliver True) (taxSecret False) ∧ ¬ Settled (taxSecret False) (mustDeliver True) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Every routine request for a relative's tax data without consent is a case. -/
theorem conflict_at (s : Request) (hday : 20270101 ≤ s.day) (hrel : s.relevant = true) (hheld : s.heldTaxData = true)
    (hs : s.notSecret = false) (hc : s.consent = false) (hsus : s.suspicion = false) : GenuineConflictAt (mustDeliver True) (taxSecret False) s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hday, hrel, trivial⟩, ⟨hheld, ?_⟩, fun c h => Answer.noConfusion (h.1.symm.trans h.2)⟩, unsettled⟩
  intro e he
  simp only [taxSecret, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact fun h => h
  · exact fun h => Bool.noConfusion (hs.symm.trans h)
  · exact fun h => Bool.noConfusion (hc.symm.trans h)
  · exact fun h => Bool.noConfusion (hsus.symm.trans h)

def witness : Request :=
  { day := 20270510, heldTaxData := true, relevant := true, consent := false, notSecret := false, suspicion := false }

/-- The witness in words: a councillor declares a spouse's yearly income. The councillor is drawn for a regular check (decree čl. 14 st. 2), and in May 2027 the Office asks the Tax Administration for the spouse's income tax data. Nothing is
suspected and the spouse has signed nothing; the consent in the form (law čl. 19 st. 4) is the councillor's. The decree orders delivery, the federal law secrecy. -/
theorem conflict : GenuineConflict (mustDeliver True) (taxSecret False) :=
  ⟨witness, conflict_at witness (by decide) rfl rfl rfl rfl rfl⟩

/-! ## Controls -/

/-- If the Office counted as the cantonal Government, or as another recipient of the list, nothing would collide. -/
theorem no_collision_if_office_is_government (s : Request) : ¬ Collide (mustDeliver True) (taxSecret True) s :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) trivial

/-- Nor if 'sva tijela' were only the bodies of the canton. -/
theorem no_collision_if_cantonal_bodies_only (s : Request) : ¬ Collide (mustDeliver False) (taxSecret False) s :=
  fun h => h.1.1.2.2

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

end BihLaw.Findings.Bih4265
