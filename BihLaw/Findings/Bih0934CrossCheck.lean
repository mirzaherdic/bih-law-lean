import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0934, cross-check (MH-1191)

Second formalization, written without reading `BihLaw.Findings.Bih0934` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-sarajevo/zakon-o-drzavnoj-sluzbi-u-kantonu-sarajevo/` (čl. 1, 2, 28, 42, 43, 48, 69, 71, 78, 79),
`corpus/fbih/zakon-o-upravnom-postupku/` (čl. 1–3, 11, 48, 83, 98, 200, 204, 208, 221–224, 227, 236) and
`corpus/fbih/zakon-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine/` (čl. 21, 35, 74a).

**The law.**

* Zakon o državnoj službi u Kantonu Sarajevo čl. 43 st. 5: "Rješenje o unapređenju donosi rukovodilac organa državne
  službe, Gradonačelnik, odnosno načelnik, a primjerak rješenja dostavlja se Agenciji."; st. 6: "Nezadovoljni državni
  službenici imaju pravo podnijeti žalbu Odboru za žalbe, u roku od 15 dana od dana donošenja rješenja o unapređenju."
* The same law, čl. 28 st. 3: "Za donošenje i dostavljanje rješenja iz stava (2) ovog člana državnom službeniku,
  primjenjuju se odgovarajuće odredbe Zakona o upravnom postupku."; st. 4: "Protiv rješenja iz stava (2) ovog člana,
  državni službenik ima pravo izjaviti žalbu Odboru državne službe za žalbe …, u roku od 15 dana od dana prijema
  rješenja, radi preispitivanja pravilnosti donesenog rješenja."
* Zakon o upravnom postupku (FBiH) čl. 227 st. 1: "Žalba protiv rješenja se podnosi u roku od 15 dana, ako zakonom nije
  drugačije određeno."; st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od
  dana dostavljanja rješenja."

**Why both bind.** ZUP čl. 1 st. 1 binds "organi uprave kantona, kao i gradske i općinske službe za upravu i drugi organi
… kad u upravnim stvarima, neposredno primjenjujući propise, rješavaju o pravima, obavezama ili pravnim interesima
građana". The cantonal law treats decisions on a civil servant's rights as such: they are a 'rješenje' (čl. 28 st. 2),
made and delivered under the ZUP (čl. 28 st. 3), with an appeal to a second-instance body (čl. 69 st. 1). ZUP čl. 1 st. 2
allows a canton only 'dopunska pravila upravnog postupka, koja moraju biti sukladna ovom zakonu', and čl. 2 lets
questions of procedure be regulated otherwise 'samo izuzetno, posebnim federalnim zakonom'.

**Readings.**

* *The person.* Čl. 227 st. 2 speaks of a person 'kojima se rješenje dostavlja'. A civil servant who applied to the
  internal notice is a party (ZUP čl. 48: 'osoba po čijem je zahtjevu pokrenut postupak …, ili koja radi zaštite svojih
  prava ili pravnih interesa ima pravo da učestvuje u postupku'), and to a party 'rješenje se mora dostaviti' (čl. 204
  st. 5). That čl. 43 st. 5 orders a copy for the Agency does not say the applicants get none. A dissatisfied civil
  servant who did not apply, or to whom nothing was delivered, is left outside `zup227`; the claim is not made for him.
* *'Ako zakonom nije drugačije određeno'* stands in čl. 227 st. 1, on the length of the period, and is absent from st. 2,
  on its start. So `zup227` does not yield. The other reading is `settled_if_st1_clause_reached_start`.
* *ZUP čl. 222 st. 2* leaves to the canton's law the 'Pravo žalbe protiv prvostepenog rješenja kantonalnih organa uprave':
  whether there is an appeal (st. 3) and to which body (st. 4). It says nothing of time limits, which čl. 227 regulates
  separately, with its own clause. It is not read as a clause by which čl. 227 st. 2 yields.
* *Čl. 43 st. 6 against čl. 28 st. 4* of the same law: the special rule prevails (`settled_within_cantonal_law`), so the
  start 'od dana prijema' does not remove the collision with the ZUP.
* *No special federal law.* The federal civil service law no longer covers cantons of its own force ('mogu se primjenjivati
  u kantonima u skladu sa zakonima kantona', čl. 74a). Were there one, ZUP čl. 2 would give way: an exception below.
* The day of the event itself is not counted (ZUP čl. 98 st. 2); that shifts both starts alike.
* 'Nezadovoljni' is no open term: it is only the wish to appeal, shown by appealing.
* *'U upravnim stvarima'* (ZUP čl. 1 st. 1): no provision says in terms that a promotion is an administrative matter. The
  blind version of this module took it to be one, in the paragraph above, without encoding it. The comparison made it an
  open term (`upravnaStvar`) in both modules, as in BIH-1442; `conflict` takes it as given.
-/

namespace BihLaw.Findings.Bih0934CrossCheck

open BihLaw

/-- What the decision (rješenje) is about. -/
inductive Predmet where
  /-- promotion to a higher post, čl. 42 and 43 -/
  | unapredjenje
  /-- another right or duty from employment, čl. 28 st. 1 -/
  | drugoPravo
  deriving Repr, DecidableEq

/-- Who made the decision (čl. 43 st. 5). -/
inductive Donosilac where
  | rukovodilacOrgana
  | gradonacelnikIliNacelnik
  deriving Repr, DecidableEq

/-- A first-instance decision on rights from employment made in a civil service body of the Canton, the City or a
municipality (čl. 1 st. 2, čl. 28 st. 1–2), and one civil servant who appeals against it. The bodies of čl. 71, to which
the law applies only 'shodno', are not modelled. Days are counted from the day the decision was made (day 0). -/
structure Situation where
  predmet : Predmet
  donosilac : Donosilac
  /-- the appellant is a civil servant dissatisfied with the decision (čl. 43 st. 6) -/
  nezadovoljniSluzbenik : Bool
  /-- the appellant is a party (ZUP čl. 48): for a promotion, he applied to the internal notice (čl. 43 st. 4) -/
  stranka : Bool
  /-- the day the decision was delivered to the appellant, if it was -/
  dostavljeno : Option Nat
  /-- the proceedings began before the cantonal law entered into force (čl. 78) -/
  zapocetoRanije : Bool
  /-- a special federal law regulates this question otherwise (ZUP čl. 2) -/
  posebanFederalniZakon : Bool
  /-- the ZUP itself sets another start because of the instruction on the remedy: the decision was supplemented at the
  party's request, or the party was wrongly sent to court (čl. 208 st. 5 and 6) -/
  drugiPocetakZbogUputstva : Bool
  deriving Repr, DecidableEq

def srcKs (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o državnoj službi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 31/16, 45/19, 6/25", article }

def srcZup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Čl. 78: "Svi postupci … rješavanja prava i obaveza proizašlih iz radnog odnosa državnih službenika, započeti prije
stupanja na snagu ovog zakona, okončat će se po odredbama zakona po kojim su započeti." -/
def ks78 : Exception Situation :=
  { source := srcKs "čl. 78", holds := fun s => s.zapocetoRanije = true }

/-- Čl. 43 st. 6: "Nezadovoljni državni službenici imaju pravo podnijeti žalbu Odboru za žalbe, u roku od 15 dana od dana
donošenja rješenja o unapređenju." Conditions: a decision on promotion; a dissatisfied civil servant. The conduct is the
day from which the body deciding whether the appeal is in time counts the 15 days: here day 0, delivered or not. -/
def ks43 : Norm Situation Nat :=
  { source := srcKs "čl. 43 st. 6",
    enacted := 20160812,
    scope := fun s => s.predmet = .unapredjenje ∧ s.nezadovoljniSluzbenik = true,
    exceptions := [ks78],
    deontic := .duty fun _ c => c = 0 }

/-- Exceptions to ZUP čl. 227 st. 2.

* Čl. 2: "Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom, urediti
  drukčije nego što su uređena ovim zakonom".
* Čl. 200 st. 3: "Glede rješavanja upravne stvari koje vrši organ izvršne vlasti, primjenjuju se odredbe ovog zakona, ako
  posebnim propisima koji uređuju ta pitanja o kojima rješenje donosi organ izvršne vlasti nije drukčije određeno." Read
  widely, against the conflict: a mayor is an executive body and čl. 43 st. 6 a special provision for his promotion decisions.
* Čl. 208 st. 5: "U takvom slučaju rok za žalbu … teče od dana dostavljanja dopunjenog rješenja."; st. 6: "rok za žalbu
  teče od dana dostavljanja rješenja suda kojim je tužba odbačena kao nedopuštena". -/
def zupIzuzeci : List (Exception Situation) :=
  [{ source := srcZup "čl. 2", holds := fun s => s.posebanFederalniZakon = true },
   { source := srcZup "čl. 200 st. 3",
     holds := fun s => s.donosilac = .gradonacelnikIliNacelnik ∧ s.predmet = .unapredjenje },
   { source := srcZup "čl. 208 st. 5 i 6", holds := fun s => s.drugiPocetakZbogUputstva = true }]

/-- ZUP čl. 1 st. 1: the bodies act under the ZUP 'kad u upravnim stvarima, neposredno primjenjujući propise, rješavaju o
pravima, obavezama ili pravnim interesima građana'. -/
def upravnaStvar : OpenTerm Situation :=
  { term := "u upravnim stvarima", source := srcZup "čl. 1 st. 1"
    decidedBy := "the Appeals Board deciding on the appeal, under court review"
    why := "the act does not define an administrative matter, nor say whether a decision on a civil servant's promotion is one" }

/-- ZUP čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana
dostavljanja rješenja." Conditions: the decision of a body bound by čl. 1 st. 1 (every `Situation` is one) in an
administrative matter (open term); the appellant is a party, and the decision was delivered to him. The period is counted from the day of that delivery. -/
def zup227 : Norm Situation Nat :=
  { source := srcZup "čl. 227 st. 2",
    scope := fun s => upravnaStvar.Holds s ∧ s.stranka = true ∧ s.dostavljeno.isSome = true,
    exceptions := zupIzuzeci,
    deontic := .duty fun s c => s.dostavljeno = some c }

/-- Wherever both govern and the decision was delivered on a later day than it was made, no start of the period honours
both. -/
theorem collide_whenever_later {s : Situation} {d : Nat} (h₁ : ks43.applies s) (h₂ : zup227.applies s)
    (hd : s.dostavljeno = some d) (hpos : 0 < d) : Collide ks43 zup227 s := by
  refine ⟨h₁, h₂, ?_⟩
  intro c h
  have e₁ : c = 0 := h.1
  have e₂ : s.dostavljeno = some c := h.2
  rw [hd] at e₂
  have e₃ : d = c := Option.some.inj e₂
  omega

/-- The head of a cantonal administrative body decided on a promotion; a civil servant who applied to the internal notice
and was not chosen received the decision five days after it was made. Proceedings under the present law, no special federal
law, a correct instruction on the remedy. -/
def svjedok : Situation := ⟨.unapredjenje, .rukovodilacOrgana, true, true, some 5, false, false, false⟩

theorem ks43_svjedok : ks43.applies svjedok := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact Bool.false_ne_true

theorem zup227_svjedok (h : Determined [upravnaStvar] svjedok) : zup227.applies svjedok := by
  refine ⟨⟨h _ (List.Mem.head _), rfl, rfl⟩, ?_⟩
  intro e he
  simp only [zup227, zupIzuzeci, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [svjedok]

/-- **The conflict.** For `svjedok` the cantonal law counts the 15 days from the day the decision was made (day 0), the ZUP
from the day he received it (day 5). It falls under čl. 43 st. 6 as the appeal of a dissatisfied civil servant against a
promotion decision, and under ZUP čl. 227 st. 2 as the appeal of a party to whom a cantonal administrative body's decision
was delivered. Taken as given: the promotion is an administrative matter (`upravnaStvar`). The laws belong to different legal orders and neither provision yields to the other. -/
theorem conflict (h : Determined [upravnaStvar] svjedok) : GenuineConflict ks43 zup227 :=
  ⟨svjedok, collide_whenever_later ks43_svjedok (zup227_svjedok h) rfl (by decide),
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## Consequences -/

/-- An appeal filed on day `dan` is in time when the 15 days are counted from day `pocetak` (ZUP čl. 98 st. 2: the day of
the event is not counted). A last day that is a holiday is not modelled. -/
def Pravovremena (pocetak dan : Nat) : Prop := dan ≤ pocetak + 15

/-- Delivered on any later day `d`, the appeal filed on the last day under the ZUP is late under the cantonal law, so it
would have to be dismissed as 'nepravovremena' (ZUP čl. 236 st. 1). -/
theorem kasni_po_kantonalnom {d : Nat} (h : 0 < d) :
    Pravovremena d (d + 15) ∧ ¬ Pravovremena 0 (d + 15) := by
  simp only [Pravovremena]; omega

/-- Delivered more than 15 days after it was made, the decision reaches the civil servant when the cantonal period has
already run out. -/
theorem istice_prije_dostave {d : Nat} (h : 15 < d) : ¬ Pravovremena 0 d := by
  simp only [Pravovremena]; omega

/-! ## Controls -/

/-- Delivered on the day it was made: both laws count from that day. -/
theorem no_collision_isti_dan {s : Situation} (h : s.dostavljeno = some 0) : ¬ Collide ks43 zup227 s :=
  fun hc => hc.2.2 0 ⟨rfl, h⟩

/-- Not delivered to the appellant: čl. 227 st. 2 sets no start for him, and this pair does not collide. -/
theorem no_collision_nedostavljeno {s : Situation} (h : s.dostavljeno = none) : ¬ Collide ks43 zup227 s := by
  intro hc
  have h' : s.dostavljeno.isSome = true := hc.2.1.1.2.2
  rw [h] at h'
  cases h'

/-- A special federal law would take the case out of the ZUP (čl. 2). -/
theorem no_collision_posebni_federalni {s : Situation} (h : s.posebanFederalniZakon = true) :
    ¬ Collide ks43 zup227 s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- On the wide reading of ZUP čl. 200 st. 3, promotion decisions of the mayors are outside the conflict. -/
theorem no_collision_nacelnik {s : Situation} (h : s.donosilac = .gradonacelnikIliNacelnik) :
    ¬ Collide ks43 zup227 s := by
  intro hc
  have hdef : zup227.Defeated s :=
    ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h, hc.1.1.1⟩
  exact not_collide_of_defeated_right hdef hc

/-- Čl. 28 st. 4 of the cantonal law: "u roku od 15 dana od dana prijema rješenja", for every decision on a civil servant's
rights and duties from employment. -/
def ks28 : Norm Situation Nat :=
  { source := srcKs "čl. 28 st. 4",
    enacted := 20160812,
    scope := fun s => s.nezadovoljniSluzbenik = true,
    exceptions := [ks78],
    deontic := .duty fun s c => s.dostavljeno = some c }

/-- Within the cantonal law čl. 43 st. 6 is *lex specialis* to čl. 28 st. 4: for promotions the start is the day the
decision is made, so čl. 28 st. 4 does not bring the cantonal law into line with the ZUP. -/
theorem settled_within_cantonal_law : Settled ks43 ks28 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { svjedok with predmet := .drugoPravo }, rfl, fun h => by cases h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The canton's general rule, čl. 28 st. 4, collides with the ZUP nowhere: receipt is delivery. -/
theorem no_collision_opce_pravilo (s : Situation) : ¬ Collide ks28 zup227 s := by
  intro hc
  obtain ⟨d, hd⟩ := Option.isSome_iff_exists.mp hc.2.1.1.2.2
  exact hc.2.2 d ⟨hd, hd⟩

/-- **The reading not adopted.** If 'ako zakonom nije drugačije određeno' (čl. 227 st. 1) reached the start of the period in
st. 2, and 'zakonom' included a law of the canton, the ZUP would yield and the pair would be settled for the cantonal law. -/
theorem settled_if_st1_clause_reached_start :
    Settled ks43 { zup227 with yields := fun src => src.rank = .law } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => cases hp.1
  | posterior => cases hp.1
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · cases h.1
    · cases h.1
    · exact h

end BihLaw.Findings.Bih0934CrossCheck
