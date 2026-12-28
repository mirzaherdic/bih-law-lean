import BihLaw.Defeasible

/-!
# BIH-3956, cross-check (MH-2781)

Second formalization, written from the claim and the articles alone, before the first module was opened.

Brčko Zakon o vlasništvu i drugim stvarnim pravima (Službeni glasnik Brčko distrikta BiH 8/24, consolidated text):
čl. 100 st. 1 lets an alteration of a building be carried out only on the agreement of all unit owners; čl. 107 st. 2
lets the owners of a majority of the shares decide on an improvement of the common parts, at their own cost or from
the reserve, without the consent of all.
-/

namespace BihLaw.Findings.Bih3956CrossCheck

open BihLaw

def act : String := "Zakon o vlasništvu i drugim stvarnim pravima"
def gazette : String :=
  "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)"

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := act, gazette := gazette, article := article }

/-- A work on a property ('nekretnina': the land with its building, čl. 91 st. 2) that its owners consider. -/
structure Work where
  /-- unit ownership is established on the property (chapter VII, čl. 91) -/
  etaznoVlasnistvo : Bool
  /-- the work alters the building ('prepravke na zgradi') -/
  prepravkaZgrade : Bool
  /-- the work repairs parts that serve the building as a whole -/
  popravkaZajednickihDijelova : Bool
  /-- a repair of parts that serve only the units of some owners (čl. 100 st. 2) -/
  popravkaDijelovaNekih : Bool
  /-- an owner alters only the owner's own unit and touches no other or common part (čl. 99 st. 1) -/
  samoVlastitiDio : Bool
  /-- the work improves the common parts and devices of the property ('poboljšanje', čl. 107 st. 1) -/
  poboljsanjeZajednickih : Bool
  /-- the work is necessary for maintenance (čl. 106, first item; čl. 60 st. 1) -/
  neophodnoZaOdrzavanje : Bool
  /-- damage threatens and the measure is urgent (čl. 111 st. 2) -/
  hitnaMjera : Bool
  /-- all unit owners have agreed to the work -/
  sporazumSvihEtaznih : Bool
  /-- without agreement, the court decided that the work is carried out (čl. 100 st. 3) -/
  sudOdlucio : Bool
  /-- shares, in thousandths of the property, of the co-owners who decided in writing for the work -/
  dijeloviZa : Nat
  /-- those co-owners bear the costs alone -/
  samiSnoseTroskove : Bool
  /-- the reserve can cover the costs and still meet the needs of regular maintenance -/
  rezervaDovoljna : Bool

/-- Whether the work is carried out. -/
structure Conduct where
  izvrsi : Bool

/-- 'pod uslovom da ta poboljšanja neće ići suviše na štetu nadglasanih suvlasnika' (čl. 107 st. 2). -/
def suviseNaStetu : OpenTerm Work where
  term := "suviše na štetu nadglasanih suvlasnika"
  source := src "čl. 107 st. 2"
  decidedBy := "the court, where an outvoted co-owner disputes the decision"
  why := "The law gives no measure of how much detriment to the outvoted co-owners is too much."

/-- The works čl. 100 st. 1 speaks of: 'Popravke na dijelovima zgrade koji služe zgradi kao cjelini, kao i prepravke
na zgradi'. -/
def Clan100Works (s : Work) : Prop :=
  s.etaznoVlasnistvo = true ∧ (s.popravkaZajednickihDijelova = true ∨ s.prepravkaZgrade = true)

/-- Čl. 100 st. 1: 'Popravke na dijelovima zgrade koji služe zgradi kao cjelini, kao i prepravke na zgradi, mogu se
vršiti samo na osnovu sporazuma svih etažnih vlasnika.' Exceptions: the court's decision where no agreement is
reached (st. 3), repairs that serve only some units (st. 2), an owner's alteration of the owner's own unit (čl. 99
st. 1), and urgent measures against a threatening damage (čl. 111 st. 2). -/
def sporazumSvih : Norm Work Conduct where
  source := src "čl. 100 st. 1"
  scope := Clan100Works
  exceptions := [
    { source := src "čl. 100 st. 3", holds := fun s => s.sporazumSvihEtaznih = false ∧ s.sudOdlucio = true },
    { source := src "čl. 100 st. 2", holds := fun s => s.popravkaDijelovaNekih = true },
    { source := src "čl. 99 st. 1", holds := fun s => s.samoVlastitiDio = true },
    { source := src "čl. 111 st. 2", holds := fun s => s.hitnaMjera = true }]
  deontic := .duty fun s c => c.izvrsi = true → s.sporazumSvihEtaznih = true

/-- The conditions of čl. 107 st. 2: an improvement of the common parts and devices of the property, decided by
'suvlasnici koji zajedno imaju većinu suvlasničkih dijelova', who 'sami snose troškove ili se ti troškovi mogu pokriti
iz rezerve, ne ugrožavajući time mogućnost da se iz rezerve podmire potrebe redovnog održavanja'. -/
def Clan107Conditions (s : Work) : Prop :=
  s.etaznoVlasnistvo = true ∧ s.poboljsanjeZajednickih = true ∧ 1000 < 2 * s.dijeloviZa ∧
    (s.samiSnoseTroskove = true ∨ s.rezervaDovoljna = true)

/-- The proviso of čl. 107 st. 2 on detriment, as the case it takes out. -/
def naSteta : Exception Work := { source := src "čl. 107 st. 2", holds := suviseNaStetu.Holds }

/-- Čl. 107 st. 2: 'Izuzetno, od odredbe stava 1 ovog člana, pristanak svih suvlasnika nije potereban ako …'. It
allows the improvement the majority decided on to be carried out.

St. 1, whose exception this is, is 'osim za one poslove koji se smatraju vanrednim poslovima'. Čl. 60 st. 1 counts
among those the larger repairs or alterations 'koje nisu nužne za održavanje', and čl. 106 counts 'građevinske promjene
neophodne za održavanje' as regular management. The exception below takes the widest reading of that clause: every
work not necessary for maintenance is out. -/
def vecinaOdlucuje : Norm Work Conduct where
  source := src "čl. 107 st. 2"
  scope := Clan107Conditions
  exceptions := [
    { source := src "čl. 107 st. 1", holds := fun s => s.neophodnoZaOdrzavanje = false }, naSteta]
  deontic := .permission fun _ c => c.izvrsi = true

/-- The old entrance stairs of a building in unit ownership must be rebuilt to keep them usable. The owners of 700 of
1000 shares decide in writing to rebuild them in another form, wider and with a ramp, and to bear the cost alone. One
unit owner does not agree; nobody has gone to court. -/
def stepenice : Work where
  etaznoVlasnistvo := true
  prepravkaZgrade := true
  popravkaZajednickihDijelova := false
  popravkaDijelovaNekih := false
  samoVlastitiDio := false
  poboljsanjeZajednickih := true
  neophodnoZaOdrzavanje := true
  hitnaMjera := false
  sporazumSvihEtaznih := false
  sudOdlucio := false
  dijeloviZa := 700
  samiSnoseTroskove := true
  rezervaDovoljna := false

/-- New lighting in the yard: a device of the property (čl. 91 st. 2: the land too), but no repair or alteration of
the building. Čl. 107 reaches it and čl. 100 does not. -/
def rasvjetaDvorista : Work := { stepenice with prepravkaZgrade := false }

/-- An alteration of the building no majority has decided on: čl. 100 reaches it and čl. 107 st. 2 does not. -/
def bezOdluke : Work := { stepenice with dijeloviZa := 300 }

/-- The conditions of the two norms cross, so *lex specialis* orders neither. -/
theorem crossing : ¬ MoreSpecific sporazumSvih vecinaOdlucuje ∧ ¬ MoreSpecific vecinaOdlucuje sporazumSvih :=
  ⟨not_moreSpecific_of (t := bezOdluke)
      (by simp [sporazumSvih, Clan100Works, bezOdluke, stepenice])
      (by simp [vecinaOdlucuje, Clan107Conditions, bezOdluke, stepenice]),
   not_moreSpecific_of (t := rasvjetaDvorista)
      (by simp [vecinaOdlucuje, Clan107Conditions, rasvjetaDvorista, stepenice])
      (by simp [sporazumSvih, Clan100Works, rasvjetaDvorista, stepenice])⟩

/-- The rebuilt stairs are an alteration of the building, so čl. 100 st. 1 forbids the work without the agreement of
all unit owners. They improve a common part ('stepenice', čl. 92 st. 5), are needed for maintenance, and a majority
that pays has decided on them, so čl. 107 st. 2 allows the work without the consent of all, unless it goes too far to
the detriment of the outvoted owner (hypothesis). Both stand in one act, no clause orders them, and the conditions
cross. -/
theorem conflict (h : ¬ suviseNaStetu.Holds stepenice) : GenuineConflict vecinaOdlucuje sporazumSvih := by
  refine ⟨stepenice, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨true⟩, rfl, ?_⟩, ?_⟩
  · simp [vecinaOdlucuje, Clan107Conditions, stepenice]
  · intro e he
    simp only [vecinaOdlucuje, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [stepenice]
    · exact h
  · simp [sporazumSvih, Clan100Works, stepenice]
  · intro e he
    simp only [sporazumSvih, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl <;> simp [stepenice]
  · simp [stepenice]
  · exact unsettled_within_act_of_incomparable rfl crossing.2 crossing.1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- Čl. 107 st. 2 if the clause on extraordinary works in st. 1 does not limit it. -/
def vecinaOdlucujeSve : Norm Work Conduct := { vecinaOdlucuje with exceptions := [naSteta] }

/-- The same stairs, sound, and altered only to make them better. -/
def zdraveStepenice : Work := { stepenice with neophodnoZaOdrzavanje := false }

/-- On that reading an alteration not needed for maintenance collides too: the conflict does not turn on the clause. -/
theorem conflict_if_extraordinary_included (h : ¬ suviseNaStetu.Holds zdraveStepenice) :
    GenuineConflict vecinaOdlucujeSve sporazumSvih := by
  refine ⟨zdraveStepenice, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨true⟩, rfl, ?_⟩, ?_⟩
  · simp [vecinaOdlucujeSve, vecinaOdlucuje, Clan107Conditions, zdraveStepenice, stepenice]
  · intro e he
    simp only [vecinaOdlucujeSve, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact h
  · simp [sporazumSvih, Clan100Works, zdraveStepenice, stepenice]
  · intro e he
    simp only [sporazumSvih, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl <;> simp [zdraveStepenice, stepenice]
  · simp [zdraveStepenice, stepenice]
  · exact unsettled_within_act_of_incomparable rfl crossing.2 crossing.1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On the reading taken, that alteration is an extraordinary work and čl. 107 does not reach it. -/
theorem no_collision_if_extraordinary : ¬ Collide vecinaOdlucuje sporazumSvih zdraveStepenice :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self .., rfl⟩

/-- Once the court has decided (čl. 100 st. 3), nothing collides. -/
theorem no_collision_after_court :
    ¬ Collide vecinaOdlucuje sporazumSvih { stepenice with sudOdlucio := true } :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self .., rfl, rfl⟩

/-- Čl. 100 st. 1 if every improvement of common parts counted as an alteration of the building. -/
def sporazumSvihSiroko : Norm Work Conduct :=
  { sporazumSvih with scope := fun s => Clan100Works s ∨ (s.etaznoVlasnistvo = true ∧ s.poboljsanjeZajednickih = true) }

/-- Main objection: then čl. 107 st. 2 would be the narrower rule and prevail. The words do not say so: čl. 107 speaks
of the devices of the whole property, čl. 100 of the building. -/
theorem settled_if_every_improvement_alters : Settled vecinaOdlucuje sporazumSvihSiroko :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr ⟨h.1, h.2.1⟩, bezOdluke,
      by simp [sporazumSvihSiroko, Clan100Works, bezOdluke, stepenice],
      by simp [vecinaOdlucuje, Clan107Conditions, bezOdluke, stepenice]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3956CrossCheck
