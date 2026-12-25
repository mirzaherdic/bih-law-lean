import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1471, cross-check (MH-1352)

Second formalization, written without reading `BihLaw.Findings.Bih1471` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1352 and the texts in `corpus/`.

**The texts**

* K10 Zakon o radu (10/22, in force 21. 9. 2022) čl. 96 st. 3: "Ako u razdoblju od jedne godine od otkazivanja ugovora o radu u
  smislu stavka 1. točka a. ovoga članka poslodavac namjerava uposliti radnika s istim kvalifikacijama i stupnjem stručne
  spreme ili na istom radnom mjestu, prije upošljavanja drugih osoba dužan je ponuditi uposlenje onim radnicima čiji su
  ugovori o radu otkazani." Čl. 110 st. 3: the same after the dismissals of čl. 109 (an employer of more than 30, at
  least five workers, within three months). Čl. 1: 'ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno'.
* K10 Uredba 4/23 (in force 20. 4. 2023) čl. 4 st. 1: admission 'na određeno i neodređeno vrijeme … vrši se na temelju provedene
  procedure obveznog javnog oglašavanja'. Čl. 12 st. 5: "Poslodavac u radni odnos prima onog kandidata koji se nalazi prvi na
  listi uspješnih kandidata, a ako on odustane i ne prihvati uposlenje poslodavac prima u radni odnos slijedećeg kandidata
  s liste uspješnih kandidata." St. 4: he must decide on the admission within eight days of the list.

**Readings**

* 'Ponuditi uposlenje' is an offer of the job, not an invitation to apply: if the worker accepts, the worker is
  employed. A worker who declines leaves both provisions honoured (`odbije_nema_sukoba`).
* The situation is one post, for which the notice was run and the list drawn up. The employer cannot then escape by
  hiring nobody (čl. 12 st. 4 and 5). Before a notice, the offer meets čl. 4 st. 1.
* Čl. 5 of the decree does not list the return of a dismissed worker; its cases, and the extension of čl. 4 st. 3, are
  exceptions here.
* Čl. 15 of the decree gives priority to 'kandidatima koji po posebnom zakonu imaju prednost u zapošljavanju', who prove
  it with documents 'prilikom prijave na javni oglas'. Whether the labour law is such a 'posebni zakon' is doubtful; the module grants
  it, as an exception, to a dismissed worker who applied and proved it. The conflict stays for one who did not: čl. 96 st. 3
  does not ask the worker to apply, and čl. 12 st. 5 knows only candidates on the list.
* 'Poseban propis' (decree čl. 1) is one that regulates the employer's admission procedure; čl. 96 st. 3 and 110 st. 3 regulate none.
* Čl. 20 st. 4 of the law asks for a notice too. How it stands to čl. 96 st. 3 is a question within the law; the ranking rule
  of čl. 12 st. 5 is the decree's alone.
-/

namespace BihLaw.Findings.Bih1471CrossCheck

open BihLaw

/-- Who may get the post. -/
inductive Osoba where
  | otkazaniRadnik
  | druga
  deriving Repr, DecidableEq

/-- The employers of Uredba čl. 1 st. 1, and the others. -/
inductive Poslodavac where
  | zavodIliUpravnaOrganizacija
  | javneOvlastiZupanijskimPropisom
  | javnaUstanovaIliPoduzece
  /-- a company; the public share of the capital in percent -/
  | gospodarskoDrustvo (udio : Nat)
  | drugi
  deriving Repr, DecidableEq

/-- The dismissal. -/
inductive Otkaz where
  /-- čl. 96 st. 1 tač. a: 'ekonomskih, tehničkih ili organizacijskih razloga' -/
  | clan96a
  /-- čl. 109: the same reasons, `radnika` employed, `otkazano` dismissed within three months -/
  | clan109 (radnika otkazano : Nat)
  /-- any other ground -/
  | drugiRazlog
  deriving Repr, DecidableEq

/-- An employer about to fill one post, with a worker it dismissed before. -/
structure Situation where
  poslodavac : Poslodavac
  /-- the admission is regulated by a special regulation (Uredba čl. 1) -/
  posebanPropis : Bool
  /-- another law or a treaty provides otherwise (Zakon čl. 1) -/
  drugimZakonomDrukcije : Bool
  otkaz : Otkaz
  /-- the admission falls within one year of the dismissal -/
  uGodiniOdOtkaza : Bool
  /-- same qualifications and level of education -/
  isteKvalifikacije : Bool
  istoRadnoMjesto : Bool
  /-- the dismissed worker would accept the job -/
  radnikPrihvata : Bool
  /-- the first candidate on the list who accepts the job (čl. 12 st. 5); `none`: no such candidate -/
  prviSListe : Option Osoba
  /-- a case of čl. 5, or the extension of čl. 4 st. 3: admission without a notice -/
  bezOglasaDopusteno : Bool
  /-- the dismissed worker applied and proved a priority under a special law (čl. 15) -/
  prednostDokazana : Bool
  deriving Repr, DecidableEq

/-- What the employer does about the post. -/
structure Postupanje where
  oglasProveden : Bool
  /-- the job is offered to the dismissed worker before anybody else is employed -/
  ponudaRadniku : Bool
  primljen : Option Osoba
  deriving Repr, DecidableEq

/-- Dismissals after which the job must be offered: čl. 96 st. 1 tač. a, and čl. 109. -/
def otkazSPravomNaPonudu : Otkaz → Prop
  | .clan96a => True
  | .clan109 r o => 30 < r ∧ 5 ≤ o
  | .drugiRazlog => False

def poslodavacIzUredbe : Poslodavac → Prop
  | .gospodarskoDrustvo u => 50 < u
  | .drugi => False
  | _ => True

def izvorZakona (clanak : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Hercegbosanske županije 10/22", article := clanak }

def izvorUredbe (clanak : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw
    act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 4/23", article := clanak }

/-- Čl. 96 st. 3 and 110 st. 3: within a year of the dismissal, for the same qualifications and level of education or the
same post, nobody else is employed before the job is offered to the dismissed worker, who gets it on accepting. Čl. 1
gives way to laws only. -/
def ponuda : Norm Situation Postupanje where
  source := izvorZakona "čl. 96 st. 3, čl. 110 st. 3"
  enacted := 20220921
  scope s := otkazSPravomNaPonudu s.otkaz ∧ s.uGodiniOdOtkaza = true ∧
    (s.isteKvalifikacije = true ∨ s.istoRadnoMjesto = true)
  exceptions := [{ source := izvorZakona "čl. 1", holds := fun s => s.drugimZakonomDrukcije = true }]
  yields src := src.rank = .law ∧ src.act ≠ "Zakon o radu"
  deontic := .duty fun s c =>
    (c.primljen = some .druga → c.ponudaRadniku = true) ∧
    (c.ponudaRadniku = true → s.radnikPrihvata = true → c.primljen = some .otkazaniRadnik)

/-- Uredba čl. 4 st. 1 and 12 st. 5: at the employers of čl. 1 st. 1, once there is a list, the employer admits, after a notice,
the first candidate on it who accepts. -/
def redoslijedListe : Norm Situation Postupanje where
  source := izvorUredbe "čl. 4 st. 1, čl. 12 st. 5"
  enacted := 20230420
  scope s := poslodavacIzUredbe s.poslodavac ∧ s.prviSListe ≠ none
  exceptions :=
    [{ source := izvorUredbe "čl. 1 st. 1 i 2", holds := fun s => s.posebanPropis = true },
     { source := izvorUredbe "čl. 4 st. 3, čl. 5", holds := fun s => s.bezOglasaDopusteno = true },
     { source := izvorUredbe "čl. 15", holds := fun s => s.prednostDokazana = true }]
  deontic := .duty fun s c => c.oglasProveden = true ∧ c.primljen = s.prviSListe

/-- A cantonal public institution dismissed a worker for economic reasons and within the year fills the same post for an
indefinite time; the notice was run and another person is first on the list; the dismissed worker would accept. -/
def svjedok : Situation :=
  { poslodavac := .javnaUstanovaIliPoduzece, posebanPropis := false, drugimZakonomDrukcije := false
    otkaz := .clan96a, uGodiniOdOtkaza := true, isteKvalifikacije := true, istoRadnoMjesto := true
    radnikPrihvata := true, prviSListe := some .druga, bezOglasaDopusteno := false, prednostDokazana := false }

/-- The same after the dismissal of five workers of forty (čl. 109, 110 st. 3). -/
def svjedokKolektivni : Situation := { svjedok with otkaz := .clan109 40 5 }

/-- Whenever somebody else is first on the list and the dismissed worker would accept, no conduct honours both: the decree
has the other person admitted, the law first the offer, and with it the dismissed worker. -/
theorem nespojivo (s : Situation) (hl : s.prviSListe = some .druga) (hr : s.radnikPrihvata = true) :
    Deontic.Clash ponuda.deontic redoslijedListe.deontic s := by
  intro c ⟨⟨h1, h2⟩, _, h3⟩
  have hd := h3.trans hl
  have hk := (h2 (h1 hd) hr).symm.trans hd
  cases hk

theorem nerijeseno : ¬ Settled ponuda redoslijedListe ∧ ¬ Settled redoslijedListe ponuda :=
  unsettled_of_rank_ne (by decide) (fun h => absurd h.1 (by decide)) id

/-- **The conflict.** Witness `svjedok`: the worker of čl. 96 st. 3 must be offered the post before anybody else is employed,
and accepts; čl. 12 st. 5 of the decree gives the same post to the person first on the list. The decree is a bylaw under
this law, so nothing reconciles them. -/
theorem conflict : GenuineConflict ponuda redoslijedListe := by
  refine ⟨svjedok, ⟨⟨⟨trivial, rfl, .inl rfl⟩, ?_⟩, ⟨⟨trivial, by decide⟩, ?_⟩, nespojivo _ rfl rfl⟩, nerijeseno⟩
  · simp [ponuda, svjedok]
  · simp [redoslijedListe, svjedok]

/-- The same for the dismissals of čl. 109 (čl. 110 st. 3). -/
theorem conflict_kolektivni : GenuineConflictAt ponuda redoslijedListe svjedokKolektivni := by
  refine ⟨⟨⟨⟨⟨(by decide : 30 < 40), (by decide : 5 ≤ 5)⟩, rfl, .inl rfl⟩, ?_⟩, ⟨⟨trivial, by decide⟩, ?_⟩, nespojivo _ rfl rfl⟩, nerijeseno⟩
  · simp [ponuda, svjedokKolektivni, svjedok]
  · simp [redoslijedListe, svjedokKolektivni, svjedok]

/-- Control: a dismissed worker who declines the offer leaves room to honour both. -/
theorem odbije_nema_sukoba (s : Situation) (h : s.radnikPrihvata = false) :
    ¬ GenuineConflictAt ponuda redoslijedListe s :=
  fun hg => hg.1.2.2 ⟨true, true, s.prviSListe⟩
    ⟨⟨fun _ => rfl, fun _ hr => by rw [h] at hr; cases hr⟩, rfl, rfl⟩

/-- Control: a dismissed worker who is first on the list gets the job under both. -/
theorem prvi_nema_sukoba (s : Situation) (h : s.prviSListe = some .otkazaniRadnik) :
    ¬ GenuineConflictAt ponuda redoslijedListe s :=
  fun hg => hg.1.2.2 ⟨true, true, s.prviSListe⟩ ⟨⟨fun _ => rfl, fun _ _ => h⟩, rfl, rfl⟩

/-- Control: where čl. 5 lets the employer admit without a notice, the decree's order of the list does not bind. -/
theorem iznimka_nema_sukoba (s : Situation) (h : s.bezOglasaDopusteno = true) :
    ¬ GenuineConflictAt ponuda redoslijedListe s :=
  not_genuine_of_defeated (.inr ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩)

end BihLaw.Findings.Bih1471CrossCheck
