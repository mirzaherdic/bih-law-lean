import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3144: a dual citizen who is in Croatia or Serbia during proceedings before an RS authority: only a citizen of Republika Srpska (Zakon o državljanstvu RS čl. 3) vs a citizen of the state where the person is (treaty with Croatia čl. 3; treaty with SR Yugoslavia čl. 5)

Formalized in MH-2162. RS law: 59/14. Treaties: Službeni glasnik BiH – Međunarodni ugovori 10/11 (Croatia), 4/03 (SR Yugoslavia).

* RS law čl. 3: 'Državljanin Republike Srpske koji ima i strano državljanstvo u postupku pred organima vlasti Republike Srpske smatra se isključivo
  državljaninom Republike Srpske.'
* Treaty with Croatia čl. 3: 'Dvojni državljanin kada se nalazi na državnom području Bosne i Hercegovine, odnosno Republike Hrvatske smatra se isključivo
  državljaninom one ugovorne strane na čijem se državnom području nalazi, ukoliko ovim Ugovorom nije drugačije određeno.'
* Treaty with SR Yugoslavia čl. 5: 'Dvojni državljanin, kada se nalazi na teritoriji Bosne i Hercegovine smatra se državljaninom Bosne i Hercegovine, odnosno
  kada se nalazi na teritoriji Savezne Republike Jugoslavije smatra se jugoslovenskim državljaninom.' No 'isključivo' here, but čl. 3 of the RS law has it:
  who is held only a citizen of Republika Srpska is not held a citizen of Serbia (`conflict`).

**Which reading.** The treaties name no authority and make no exception for proceedings at home; taken at their word they bind an authority in Banja Luka too. The
other reading is strong: such a clause usually tells each state how to treat the persons in **its own** territory, and čl. 4 (Croatia) and čl. 6 (SR
Yugoslavia), which give the dual citizen the rights and duties of the state where the person is, fit that. Then an RS authority is not addressed about
a person in Zagreb, and nothing collides (`no_collision_if_own_territory`). The text does not decide.

**'Ukoliko ovim Ugovorom nije drugačije određeno'** (Croatia): military service, voting, diplomatic protection, repatriation (čl. 5 to 8) have their own rules. It is
written as an exception; the proceedings of the witness concern none of them. The treaty with SR Yugoslavia has like rules (čl. 7 to 11), left out in the same way.

**Force.** The days of entry into force of the treaties were not found. The FBiH rulebook 85/16 čl. 30 says that the treaty with SR Yugoslavia is now applied to Serbia and lists
that with Croatia among the treaties concluded. `conflict` rests on the first, `conflict_croatia` on the second.

**Priority.** An entity law and treaties of BiH: two legal orders, no clause of either gives way.

Modelling choices.
* Conduct: as whose citizen the authority treats the party.
-/

namespace BihLaw.Findings.Bih3144

open BihLaw

inductive Where where
  | bih
  | croatia
  /-- the territory of SR Yugoslavia that is now Serbia -/
  | serbia
  | thirdState
  deriving DecidableEq, Repr

/-- A party to proceedings before an authority of Republika Srpska in which citizenship counts, on a day of the proceedings. -/
structure Party where
  citizenRS : Bool
  citizenCroatia : Bool
  citizenSerbia : Bool
  /-- where the party is -/
  isIn : Where
  /-- the matter is one for which the treaty has another rule (Croatia čl. 5 to 8, SR Yugoslavia čl. 7 to 11) -/
  ruledOtherwise : Bool
  deriving Repr

/-- As whose citizen the authority treats the party. -/
structure Treatment where
  asRS : Bool
  asCroatian : Bool
  asSerbian : Bool

/-- RS law čl. 3 (quoted above). Conditions encoded: a citizen of Republika Srpska with a foreign citizenship, in proceedings before its authorities (every
situation here). Compliant: held a citizen of Republika Srpska and of no other state. -/
def onlyRS : Norm Party Treatment :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 59/14", article := "čl. 3" }
    scope := fun p => p.citizenRS = true ∧ (p.citizenCroatia = true ∨ p.citizenSerbia = true)
    deontic := .duty fun _ t => t.asRS = true ∧ t.asCroatian = false ∧ t.asSerbian = false }

def yugoslavTreaty (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Ugovor o dvojnom državljanstvu između Bosne i Hercegovine i Savezne Republike Jugoslavije",
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 4/03", article }

def croatianTreaty (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Ugovor između Bosne i Hercegovine i Republike Hrvatske o dvojnom državljanstvu",
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 10/11", article }

/-- Treaty with SR Yugoslavia čl. 5 (quoted above), the part on its territory, for the parties in `addressed`. Conditions encoded: a citizen of BiH (čl. 2 st. 1
of the RS law) and of Serbia; is there. Exception: another rule of the treaty. Compliant: held its citizen. -/
def serbianAmong (addressed : Party → Prop) : Norm Party Treatment :=
  { source := yugoslavTreaty "čl. 5"
    scope := fun p => p.citizenRS = true ∧ p.citizenSerbia = true ∧ p.isIn = .serbia ∧ addressed p
    exceptions := [{ source := yugoslavTreaty "čl. 7 to 11", holds := fun p => p.ruledOtherwise = true }]
    deontic := .duty fun _ t => t.asSerbian = true }

/-- Treaty with Croatia čl. 3 (quoted above), the part on its territory. Compliant: held a citizen of Croatia only. -/
def croatianAmong (addressed : Party → Prop) : Norm Party Treatment :=
  { source := croatianTreaty "čl. 3"
    scope := fun p => p.citizenRS = true ∧ p.citizenCroatia = true ∧ p.isIn = .croatia ∧ addressed p
    exceptions := [{ source := croatianTreaty "čl. 3, 5 to 8", holds := fun p => p.ruledOtherwise = true }]
    deontic := .duty fun _ t => t.asCroatian = true ∧ t.asRS = false }

def serbian : Norm Party Treatment := serbianAmong fun _ => True
def croatian : Norm Party Treatment := croatianAmong fun _ => True

/-- A citizen of Republika Srpska and Serbia, in Novi Sad during proceedings in Banja Luka led through a lawyer. -/
def noviSad : Party := ⟨true, false, true, .serbia, false⟩

/-- A citizen of Republika Srpska and Croatia, in Zagreb during such proceedings. -/
def zagreb : Party := ⟨true, true, false, .croatia, false⟩

/-- Witness: `noviSad`. Čl. 3 has the authority hold the party a citizen of Republika Srpska only; čl. 5 of the treaty holds the party a citizen of Serbia. -/
theorem conflict : GenuineConflict onlyRS serbian :=
  ⟨noviSad,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩,
      ⟨⟨rfl, rfl, rfl, trivial⟩, by
        intro e he hh
        cases he with
        | head => exact Bool.noConfusion hh
        | tail _ h => cases h⟩,
      fun _ ⟨h, h'⟩ => Bool.noConfusion (h.2.2.symm.trans h')⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same with the treaty with Croatia, where each rule excludes what the other asks. -/
theorem conflict_croatia : GenuineConflict onlyRS croatian :=
  ⟨zagreb,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
      ⟨⟨rfl, rfl, rfl, trivial⟩, by
        intro e he hh
        cases he with
        | head => exact Bool.noConfusion hh
        | tail _ h => cases h⟩,
      fun _ ⟨h, h'⟩ => Bool.noConfusion (h.1.symm.trans h'.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading: an authority in BiH is addressed only about persons in BiH. Then neither treaty meets čl. 3. -/
theorem no_collision_if_own_territory (p : Party) :
    ¬ Collide onlyRS (serbianAmong fun p => p.isIn = .bih) p ∧ ¬ Collide onlyRS (croatianAmong fun p => p.isIn = .bih) p :=
  ⟨fun ⟨_, h, _⟩ => Where.noConfusion (h.1.2.2.1.symm.trans h.1.2.2.2),
   fun ⟨_, h, _⟩ => Where.noConfusion (h.1.2.2.1.symm.trans h.1.2.2.2)⟩

/-- Control: while the party is in BiH, čl. 3 meets neither rule on the other state's territory. -/
theorem no_collision_in_bih (p : Party) (h : p.isIn = .bih) : ¬ Collide onlyRS serbian p ∧ ¬ Collide onlyRS croatian p :=
  ⟨fun ⟨_, hb, _⟩ => Where.noConfusion (h.symm.trans hb.1.2.2.1), fun ⟨_, hb, _⟩ => Where.noConfusion (h.symm.trans hb.1.2.2.1)⟩

end BihLaw.Findings.Bih3144
