import BihLaw.Defeasible

/-!
# BIH-4097: reserve assets of the Central Bank: the Board may acquire and hold gold, foreign cash and deposits with foreign banks (Zakon o Centralnoj banci čl. 34 st. 1, čl. 31 st. 2) vs foreign assets are invested only in liquid securities of a government or central bank (čl. 50 st. 2)

Formalized in MH-3555.

**The text.**
* čl. 34 st. 1: 'U skladu sa odredbama stavova 2. i 3. ovog člana, Upravno vijeće Centralne banke ima ovlaštenje da preduzme sve neophodne djelatnosti u cilju sticanja, držanja i raspolaganja deviznom
  rezervnom aktivom na siguran i profitabilan način, kako je definisano članom 31. stav 2. ovog zakona.'
* čl. 31 st. 2 tač. b, 'Aktiva': (A) gold, other precious metals and stones; (B) foreign cash; (C) 'svako potraživanje naplativo u slobodno konvertibilnoj valuti … u knjigama stranih centralnih banaka
  ili drugih stranih finansijskih institucija'; (D) SDRs; (E) debt securities issued by residents of other countries, payable in a freely convertible currency; (F) forward purchases and repurchase
  agreements.
* čl. 50 st. 2: 'Centralna banka investira stranu aktivu u skladu sa principima i praksom zdravog ulaganja i samo u likvidnim vrijednosnim papirima koje izdaje Vlada ili centralna banka zemlje u čijoj
  valuti su izraženi vrijednosni papiri.'
* čl. 74 tač. b: 'vrijednosni papir' is 'svaki prenosivi instrument zaduživanja' or an equal one. A deposit is not transferable, so it is no security.

**Modelling choices.**
* Situation: one asset the Bank considers, with its purpose. Conduct: to acquire it or not. The sound principles of čl. 50 st. 2 stand beside 'samo' ('i samo') and only add to the ban; they are left out.
* 'Investira' is taken in its narrow sense, placing for a return; gold or cash held for other ends is then outside čl. 50 st. 2. The witness is a term deposit, which is placed for interest; a bond of a
  foreign company (point E) is the second case (`collide_company_bond`).
* **Open terms.** Whether a step is 'neophodna', and the manner 'siguran i profitabilan', are for the Board: hypotheses of the theorem.
* **The conditions cross.** Čl. 34 also covers assets held without investing them (cash for the exchange duty of čl. 33); čl. 50 st. 2 speaks of 'strana aktiva', not of the reserve, and also covers
  foreign assets that čl. 31 st. 2 does not list, such as those in a currency that is not freely convertible. One act: no *posterior*.
* **Readings not taken**, which no words exclude: čl. 50 st. 2 is the limit within which the Board uses čl. 34 (`not_genuine_if_limit`; čl. 34 names as limits only its own st. 2 and 3, and čl. 50 st. 1 lets
  the reserve consist of all the assets of čl. 31 st. 2); 'strana aktiva' means only the assets of čl. 31 st. 2, so that the rule on investing them is the narrower one (`settled_if_same_assets`).
  If čl. 31 st. 2 only counts reserves and čl. 34 allows no more than čl. 50, the result is that of the limit.
-/

namespace BihLaw.Findings.Bih4097

open BihLaw

inductive Asset where
  /-- čl. 31 st. 2 (A) -/
  | gold
  /-- čl. 31 st. 2 (B) -/
  | foreignCash
  /-- a claim on a foreign financial institution, čl. 31 st. 2 (C) -/
  | depositAbroad
  /-- a debt security of a foreign company or bank, čl. 31 st. 2 (E) -/
  | companyBond
  /-- a liquid security of the government or central bank in whose currency it is issued, čl. 50 st. 2 and, if convertible, čl. 31 st. 2 (E) -/
  | governmentSecurity
  deriving DecidableEq, Repr

structure Case where
  asset : Asset
  /-- payable in a freely convertible currency; of no meaning for gold -/
  convertible : Bool
  /-- the asset is placed for a return -/
  investing : Bool
  /-- the limit of čl. 34 st. 2 on reserves in other currencies than the euro is kept -/
  currencyLimitKept : Bool
  /-- the limit of čl. 34 st. 3 on liabilities in foreign currency is kept -/
  liabilityLimitKept : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | acquire
  | refrain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article }

def necessary : OpenTerm Case :=
  { term := "sve neophodne djelatnosti", source := src "čl. 34 st. 1", decidedBy := "the Governing Board of the Central Bank",
    why := "the law gives no criteria" }

def safeAndProfitable : OpenTerm Case :=
  { term := "na siguran i profitabilan način", source := src "čl. 34 st. 1", decidedBy := "the Governing Board of the Central Bank",
    why := "the law gives no criteria" }

def terms : List (OpenTerm Case) := [necessary, safeAndProfitable]

/-- The list of čl. 31 st. 2: gold, or anything else of `Asset` in a freely convertible currency. -/
def ReserveAsset (s : Case) : Prop := s.asset = .gold ∨ s.convertible = true

/-- čl. 34 st. 1 with čl. 31 st. 2 (quoted above). Conditions: an asset of the list; the limits of st. 2 and 3 kept; the step necessary, the manner safe and profitable. Allowed: to acquire it. -/
def power : Norm Case Conduct :=
  { source := src "čl. 34 st. 1, čl. 31 st. 2"
    scope := fun s => ReserveAsset s ∧ s.currencyLimitKept = true ∧ s.liabilityLimitKept = true ∧ Determined terms s
    deontic := .permission fun _ c => c = .acquire }

/-- čl. 50 st. 2 (quoted above). Condition: a foreign asset is placed for a return. Required: nothing is acquired but a liquid government or central bank security. -/
def onlySecurities : Norm Case Conduct :=
  { source := src "čl. 50 st. 2"
    scope := fun s => s.investing = true
    deontic := .duty fun s c => c = .acquire → s.asset = .governmentSecurity }

/-- A term deposit in euro with a foreign commercial bank. -/
def witness : Case := { asset := .depositAbroad, convertible := true, investing := true, currencyLimitKept := true, liabilityLimitKept := true }

/-- Foreign cash kept for the exchange of convertible marks (čl. 33). -/
def cashKept : Case := { witness with asset := .foreignCash, investing := false }

/-- Every listed asset placed for a return that is no government or central bank security. -/
theorem every_other_asset (s : Case) (h : power.scope s) (hi : s.investing = true) (ha : s.asset ≠ .governmentSecurity) :
    Collide power onlySecurities s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hi, .acquire, rfl, fun hd => ha (hd rfl)⟩

theorem unsettled (hc : Determined terms cashKept) : ¬ Settled power onlySecurities ∧ ¬ Settled onlySecurities power :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := cashKept) ⟨Or.inr rfl, rfl, rfl, hc⟩ (fun h => Bool.noConfusion h))
    (not_moreSpecific_of (t := { witness with asset := .governmentSecurity, convertible := false }) rfl
      (fun h => h.1.elim (fun h => Asset.noConfusion h) (fun h => Bool.noConfusion h)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: the Board places euro reserves as a term deposit with a foreign commercial bank. The claim is an asset of čl. 31 st. 2 (C), which čl. 34 st. 1 lets it acquire and hold; čl. 50 st. 2
lets foreign assets be invested only in government or central bank securities, and a deposit is none. `hw` and `hc`: the Board finds the deposit, and keeping cash for the exchange duty, necessary, safe and
profitable. `hc` is used only to show that čl. 34 reaches beyond investing. -/
theorem conflict (hw : Determined terms witness) (hc : Determined terms cashKept) : GenuineConflict power onlySecurities :=
  ⟨witness, every_other_asset witness ⟨Or.inr rfl, rfl, rfl, hw⟩ rfl (fun h => Asset.noConfusion h), unsettled hc⟩

/-- The same with a euro bond of a foreign company, a security that no government or central bank issued. -/
theorem collide_company_bond (h : Determined terms { witness with asset := .companyBond }) :
    Collide power onlySecurities { witness with asset := .companyBond } :=
  every_other_asset _ ⟨Or.inr rfl, rfl, rfl, h⟩ rfl (fun h => Asset.noConfusion h)

/-! ## Controls: the readings not taken -/

/-- čl. 34 if čl. 50 st. 2 limited the power. -/
def powerLimited : Norm Case Conduct :=
  { power with exceptions := [{ source := src "čl. 50 st. 2", holds := fun s => s.investing = true ∧ s.asset ≠ .governmentSecurity }] }

theorem not_genuine_if_limit : ¬ GenuineConflict powerLimited onlySecurities := by
  rintro ⟨s, ⟨ha, hb, c, _, hn⟩, _⟩
  apply hn
  intro _
  have h := ha.2 _ (List.mem_singleton.mpr rfl)
  cases hs : s.asset <;> first | rfl | exact absurd ⟨hb.1, by rw [hs]; intro h; cases h⟩ h

/-- čl. 50 st. 2 if it spoke only of assets that čl. 34 covers. -/
def onlySecuritiesReserve : Norm Case Conduct :=
  { onlySecurities with scope := fun s => s.investing = true ∧ power.scope s }

/-- Then the rule on investing is the narrower one and prevails. -/
theorem settled_if_same_assets (hc : Determined terms cashKept) : Settled onlySecuritiesReserve power :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, cashKept, ⟨Or.inr rfl, rfl, rfl, hc⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4097
