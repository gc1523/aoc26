import std/os/file
import std/os/path

lazy type stream<a>
  StreamCons(head : a, tail : stream<a>)
  lazy Cycle(xs : list<a>, ys : list<a>) ->
    match ys
      Cons(y, rest) -> StreamCons(y, Cycle(xs, rest))
      Nil -> Cycle(xs, xs)

fun cycle(xs : list<a>) : stream<a>
  Cycle(xs, xs)

fun stream/first(s : stream<a>) : div a
  match s
    StreamCons(h, _) -> h

fun stream/advance(s : stream<a>) : div stream<a>
  match s
    StreamCons(_, t) -> t

fun walk(pos : stream<char>, targets : list<char>, acc : int) : div int
  match targets
    Nil -> acc
    Cons(t, rest) ->
      val next = pos.advance
      if next.first == t then walk(next, rest, acc+1)
      else walk(next, targets, acc + 1)

// Advance the stream n steps.
fun stream/drop(s : stream<a>, n : int) : div stream<a>
  if n <= 0 then s else s.advance.drop(n - 1)

// Steps to the *next* waypoint of colour `target` (always at least 1).
fun distance(pos : stream<char>, target : char) : div int
  val next = pos.advance
  if next.first == target then 1 else 1 + next.distance(target)

// Remove one occurrence of `target` from the counts.
fun decrement(xs : list<(char,int)>, target : char) : list<(char,int)>
  match xs
    Nil -> Nil
    Cons((k, c), rest) ->
      if k == target then (if c > 1 then Cons((k, c - 1), rest) else rest)
      else Cons((k, c), rest.decrement(target))

// Add one occurrence of `t` to the counts.
fun increment(xs : list<(char,int)>, t : char) : list<(char,int)>
  match xs
    Nil -> [(t, 1)]
    Cons((k, c), rest) ->
      if k == t then Cons((k, c + 1), rest)
      else Cons((k, c), rest.increment(t))

// The remaining colour that is furthest away from `pos`.
fun max-distance(xs : list<(char,int)>, pos : stream<char>) : div (char, int)
  xs.foldl((' ', 0)) fn(best, kc)
    val d = pos.distance(kc.fst)
    if d > best.snd then (kc.fst, d) else best

fun max-distance-walk(pos : stream<char>, counts : list<(char,int)>, acc : int) : div int
  match counts
    Nil -> acc
    _ ->
      val (target, dist) = counts.max-distance(pos)
      max-distance-walk(pos.drop(dist), counts.decrement(target), acc + dist)

pub fun main()
  val targets = read-text-file("input.txt".path).trim.list
  println(walk(cycle("roygbv".list), targets, 0))

  val counts = targets.foldl([], increment)
  println(max-distance-walk(cycle("roygbv".list), counts, 0))


