import BihLaw.Defeasible

/-!
# BIH-3843 (rejected): a company registered in FBiH and managed from abroad: a resident (FBiH Zakon o porezu na dobit čl. 5 st. 1) and a non-resident (čl. 5 st. 2)

Službene novine Federacije BiH 15/16, 15/20. Examined in MH-2583.

* čl. 5 st. 1: "Rezident Federacije, u svrhu ovog zakona, jeste pravno lice koje ispunjava jedan od sljedećih uvjeta: 1. sjedište pravnog lica je upisano u sudski
  registar poslovnih subjekata u Federaciji, 2. mjesto stvarne uprave i nadzor poslovanja pravnog lica se nalazi na teritoriji Federacije."
* čl. 5 st. 2: "Nerezidentom se smatra pravno lice čije je sjedište van granica Bosne i Hercegovine i/ili čije se mjesto stvarne uprave i nadzora poslovanja nalazi van
  granica Bosne i Hercegovine."
* čl. 3 st. 1: "Obveznik poreza na dobit je privredno društvo i drugo pravno lice rezident Federacije koji privrednu djelatnost obavlja samostalno i trajno … na tržištu u
  Federaciji, Republici Srpskoj, Brčko Distriktu … ili na inozemnom tržištu radi ostvarivanja dobiti."
* čl. 3 st. 4: "Obveznik je i nerezident na osnovu ostvarenog prihoda od rezidenta Federacije."

**Why rejected: both liabilities can be honoured together.** The company is both by the words of čl. 5 (`both_at_once`); that alone is no contradiction, because the act does
not define a non-resident as whoever is not a resident: a company of Banja Luka is neither (`neither`). What follows from each status is a liability. Čl. 3 st. 1 makes
the company liable for its profit from every market; čl. 3 st. 4 makes "i" (also) a non-resident liable for income from residents of the Federation. St. 4 adds taxpayers; it has no
"samo", and it does not say that a non-resident may leave other profit out when another paragraph makes it liable for that. The company that is taxed on
everything honours both (`not_genuine`). A liability that ends somewhere is no permission: BIH-0133 and 1633 were decided alike for time limits.

What remains is no collision: the same income may bear withholding tax (čl. 38) and be in the base of the profit tax. The act does not call the withheld tax final, as the
RS act does. A tax treaty has priority (čl. 35 st. 1).

**The readings not taken.**
* Čl. 3 st. 4 as a limit: whoever is a non-resident is liable for that income only and may leave the rest out. The conditions cross and the conflict is genuine
  (`conflict_if_limit`).
* "i/ili" as 'and' only: nobody is both (`apart_if_and`). The words say otherwise.
-/

namespace BihLaw.Findings.Bih3843

open BihLaw

inductive Place where
  | federation
  | rsOrBrcko
  | abroad
  deriving DecidableEq

/-- A legal person not exempt under čl. 4 and without a permanent establishment as a separate taxpayer (čl. 3 st. 3), in a tax period. -/
structure Company where
  /-- "sjedište"; in the Federation: entered in its court register -/
  seat : Place
  /-- "mjesto stvarne uprave i nadzora poslovanja" -/
  management : Place
  /-- "privrednu djelatnost obavlja samostalno i trajno … radi ostvarivanja dobiti" -/
  trades : Bool
  /-- earned from residents of the Federation, in KM -/
  fromResidents : Nat
  /-- earned elsewhere, in KM -/
  elsewhere : Nat

/-- What of the earnings is taxed, in KM. -/
structure Taxed where
  fromResidents : Nat
  elsewhere : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

/-- čl. 5 st. 1: one of the two is enough. -/
def Resident (c : Company) : Prop := c.seat = .federation ∨ c.management = .federation

/-- čl. 5 st. 2, "i/ili". -/
def NonResident (c : Company) : Prop := c.seat = .abroad ∨ c.management = .abroad

/-- Čl. 3 st. 1 with čl. 5 st. 1. Conditions: a resident; an independent and lasting activity for profit. Compliant: the earnings from every market are taxed. -/
def residentLiable : Norm Company Taxed :=
  { source := src "čl. 3 st. 1"
    scope := fun c => Resident c ∧ c.trades = true
    deontic := .duty fun c t => t.fromResidents = c.fromResidents ∧ t.elsewhere = c.elsewhere }

/-- Čl. 3 st. 4 with čl. 5 st. 2, as written. Conditions: a non-resident with income from residents of the Federation. Compliant: that income is taxed. -/
def nonResidentLiable : Norm Company Taxed :=
  { source := src "čl. 3 st. 4"
    scope := fun c => NonResident c ∧ 0 < c.fromResidents
    deontic := .duty fun c t => t.fromResidents = c.fromResidents }

/-- The rejection: taxed on everything, the company honours both, whatever it earns. -/
theorem not_genuine : ¬ GenuineConflict nonResidentLiable residentLiable :=
  fun ⟨c, hc, _⟩ => hc.2.2 ⟨c.fromResidents, c.elsewhere⟩ ⟨rfl, rfl, rfl⟩

/-- Entered in the court register in Sarajevo, managed from Vienna; 100.000 KM from residents, 500.000 KM from Germany. -/
def managedFromVienna : Company :=
  { seat := .federation, management := .abroad, trades := true, fromResidents := 100000, elsewhere := 500000 }

theorem both_at_once : Resident managedFromVienna ∧ NonResident managedFromVienna := ⟨Or.inl rfl, Or.inr rfl⟩

/-- Seat and management in Banja Luka. -/
def banjaLuka : Company := { managedFromVienna with seat := .rsOrBrcko, management := .rsOrBrcko }

/-- The two terms are not complements. -/
theorem neither : ¬ Resident banjaLuka ∧ ¬ NonResident banjaLuka :=
  ⟨fun h => h.elim Place.noConfusion Place.noConfusion, fun h => h.elim Place.noConfusion Place.noConfusion⟩

/-! ## The readings not taken -/

/-- Čl. 3 st. 4 as a limit: a non-resident is taxed on income from residents and may leave the rest out. -/
def onlyThatIncome : Norm Company Taxed :=
  { nonResidentLiable with
    deontic := .permission fun c t => t.fromResidents = c.fromResidents ∧ t.elsewhere = 0 }

/-- Then the company may leave the German profit out, and must have it taxed. -/
theorem conflict_if_limit : GenuineConflict onlyThatIncome residentLiable := by
  refine ⟨managedFromVienna, ⟨Norm.applies_of_no_exceptions rfl ⟨both_at_once.2, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨both_at_once.1, rfl⟩, ⟨100000, 0⟩, ⟨rfl, rfl⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      -- a company of Vienna, managed there
      (not_moreSpecific_of (t := { managedFromVienna with seat := .abroad }) ⟨Or.inl rfl, by decide⟩
        (fun h => h.1.elim Place.noConfusion Place.noConfusion))
      -- a company of Sarajevo, managed there
      (not_moreSpecific_of (t := { managedFromVienna with management := .federation }) ⟨Or.inl rfl, rfl⟩
        (fun h => h.1.elim Place.noConfusion Place.noConfusion))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The limit for companies with both places abroad only. -/
def onlyIfBothAbroad : Norm Company Taxed :=
  { onlyThatIncome with scope := fun c => (c.seat = .abroad ∧ c.management = .abroad) ∧ 0 < c.fromResidents }

theorem apart_if_and : ¬ GenuineConflict onlyIfBothAbroad residentLiable :=
  fun ⟨_, hc, _⟩ => hc.2.1.1.1.elim
    (fun h => Place.noConfusion (h.symm.trans hc.1.1.1.1))
    (fun h => Place.noConfusion (h.symm.trans hc.1.1.1.2))

end BihLaw.Findings.Bih3843
