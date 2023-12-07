/*
--- Day 5: If You Give A Seed A Fertilizer ---
You take the boat and find the gardener right where you were told he would be: managing a giant "garden" that looks more to you like a farm.

"A water source? Island Island is the water source!" You point out that Snow Island isn't receiving any water.

"Oh, we had to stop the water because we ran out of sand to filter it with! Can't make snow with dirty water. Don't worry, I'm sure we'll get more sand soon; we only turned off the water a few days... weeks... oh no." His face sinks into a look of horrified realization.

"I've been so busy making sure everyone here has food that I completely forgot to check why we stopped getting more sand! There's a ferry leaving soon that is headed over in that direction - it's much faster than your boat. Could you please go check it out?"

You barely have time to agree to this request when he brings up another. "While you wait for the ferry, maybe you can help us with our food production problem. The latest Island Island Almanac just arrived and we're having trouble making sense of it."

The almanac (your puzzle input) lists all of the seeds that need to be planted. It also lists what type of soil to use with each kind of seed, what type of fertilizer to use with each kind of soil, what type of water to use with each kind of fertilizer, and so on. Every type of seed, soil, fertilizer and so on is identified with a number, but numbers are reused by each category - that is, soil 123 and fertilizer 123 aren't necessarily related to each other.

For example:

seeds: 79 14 55 13

seed-to-soil map:
50 98 2
52 50 48

soil-to-fertilizer map:
0 15 37
37 52 2
39 0 15

fertilizer-to-water map:
49 53 8
0 11 42
42 0 7
57 7 4

water-to-light map:
88 18 7
18 25 70

light-to-temperature map:
45 77 23
81 45 19
68 64 13

temperature-to-humidity map:
0 69 1
1 0 69

humidity-to-location map:
60 56 37
56 93 4
The almanac starts by listing which seeds need to be planted: seeds 79, 14, 55, and 13.

The rest of the almanac contains a list of maps which describe how to convert numbers from a source category into numbers in a destination category. That is, the section that starts with seed-to-soil map: describes how to convert a seed number (the source) to a soil number (the destination). This lets the gardener and his team know which soil to use with which seeds, which water to use with which fertilizer, and so on.

Rather than list every source number and its corresponding destination number one by one, the maps describe entire ranges of numbers that can be converted. Each line within a map contains three numbers: the destination range start, the source range start, and the range length.

Consider again the example seed-to-soil map:

50 98 2
52 50 48
The first line has a destination range start of 50, a source range start of 98, and a range length of 2. This line means that the source range starts at 98 and contains two values: 98 and 99. The destination range is the same length, but it starts at 50, so its two values are 50 and 51. With this information, you know that seed number 98 corresponds to soil number 50 and that seed number 99 corresponds to soil number 51.

The second line means that the source range starts at 50 and contains 48 values: 50, 51, ..., 96, 97. This corresponds to a destination range starting at 52 and also containing 48 values: 52, 53, ..., 98, 99. So, seed number 53 corresponds to soil number 55.

Any source numbers that aren't mapped correspond to the same destination number. So, seed number 10 corresponds to soil number 10.

So, the entire list of seed numbers and their corresponding soil numbers looks like this:

seed  soil
0     0
1     1
...   ...
48    48
49    49
50    52
51    53
...   ...
96    98
97    99
98    50
99    51
With this map, you can look up the soil number required for each initial seed number:

Seed number 79 corresponds to soil number 81.
Seed number 14 corresponds to soil number 14.
Seed number 55 corresponds to soil number 57.
Seed number 13 corresponds to soil number 13.
The gardener and his team want to get started as soon as possible, so they'd like to know the closest location that needs a seed. Using these maps, find the lowest location number that corresponds to any of the initial seeds. To do this, you'll need to convert each seed number through other categories until you can find its corresponding location number. In this example, the corresponding types are:

Seed 79, soil 81, fertilizer 81, water 81, light 74, temperature 78, humidity 78, location 82.
Seed 14, soil 14, fertilizer 53, water 49, light 42, temperature 42, humidity 43, location 43.
Seed 55, soil 57, fertilizer 57, water 53, light 46, temperature 82, humidity 82, location 86.
Seed 13, soil 13, fertilizer 52, water 41, light 34, temperature 34, humidity 35, location 35.
So, the lowest location number in this example is 35.

What is the lowest location number that corresponds to any of the initial seed numbers?

--- Part Two ---
Everyone will starve if you only plant such a small number of seeds. Re-reading the almanac, it looks like the seeds: line actually describes ranges of seed numbers.

The values on the initial seeds: line come in pairs. Within each pair, the first value is the start of the range and the second value is the length of the range. So, in the first line of the example above:

seeds: 79 14 55 13
This line describes two ranges of seed numbers to be planted in the garden. The first range starts with seed number 79 and contains 14 values: 79, 80, ..., 91, 92. The second range starts with seed number 55 and contains 13 values: 55, 56, ..., 66, 67.

Now, rather than considering four seed numbers, you need to consider a total of 27 seed numbers.

In the above example, the lowest location number can be obtained from seed number 82, which corresponds to soil 84, fertilizer 84, water 84, light 77, temperature 45, humidity 46, and location 46. So, the lowest location number is 46.

Consider all of the initial seed numbers listed in the ranges on the first line of the almanac. What is the lowest location number that corresponds to any of the initial seed numbers?
*/
import 'dart:io';
import 'dart:isolate';

import 'package:collection/collection.dart';

Future<void> main(List<String> args) async {
  final regex = RegExp(
    r'seeds: ([\d ]+)\n\nseed-to-soil map:\n([\d \n]+)\n\nsoil-to-fertilizer map:\n([\d \n]+)\n\nfertilizer-to-water map:\n([\d \n]+)\n\nwater-to-light map:\n([\d \n]+)\n\nlight-to-temperature map:\n([\d \n]+)\n\ntemperature-to-humidity map:\n([\d \n]+)\n\nhumidity-to-location map:\n([\d \n]+)',
  );

  final match = regex.firstMatch(input);
  if (match == null) exit(1);

  final seedsString = match.group(1)?.trim();
  final seedToSoilString = match.group(2)?.trim();
  final soilToFertilizerString = match.group(3)?.trim();
  final fertilizerToWaterString = match.group(4)?.trim();
  final waterToLightString = match.group(5)?.trim();
  final lightToTemperatureString = match.group(6)?.trim();
  final temperatureToHumidityString = match.group(7)?.trim();
  final humidityToLocationString = match.group(8)?.trim();
  if (seedsString == null ||
      seedToSoilString == null ||
      soilToFertilizerString == null ||
      fertilizerToWaterString == null ||
      waterToLightString == null ||
      lightToTemperatureString == null ||
      temperatureToHumidityString == null ||
      humidityToLocationString == null) exit(1);

  final seedRanges = seedsString
      .split(' ')
      .map(int.tryParse)
      .nonNulls
      .slices(2)
      .map(
        (e) => e.length != 2
            ? throw Exception('invalid seed range')
            : (start: e.first, length: e.last),
      )
      .toList();

  final seedToSoilMap = AlmanacMap.fromString(seedToSoilString);
  final soilToFertilizerMap = AlmanacMap.fromString(soilToFertilizerString);
  final fertilizerToWaterMap = AlmanacMap.fromString(fertilizerToWaterString);
  final waterToLightMap = AlmanacMap.fromString(waterToLightString);
  final lightToTemperatureMap = AlmanacMap.fromString(lightToTemperatureString);
  final temperatureToHumidityMap = AlmanacMap.fromString(temperatureToHumidityString);
  final humidityToLocationMap = AlmanacMap.fromString(humidityToLocationString);

  List<int> processRange(int start, int length) {
    return () sync* {
      for (var i = 0; i < length; i++) {
        yield start + i;
      }
    }()
        .map(
          (e) => humidityToLocationMap.map(
            temperatureToHumidityMap.map(
              lightToTemperatureMap.map(
                waterToLightMap.map(
                  fertilizerToWaterMap.map(
                    soilToFertilizerMap.map(
                      seedToSoilMap.map(e),
                    ),
                  ),
                ),
              ),
            ),
          ),
        )
        .toList();
  }

  final locations = <int>[];
  final futures = <Future>[];
  for (var i = 0; i < seedRanges.length; i++) {
    final range = seedRanges[i];
    print('processing range $i');

    futures.add(
      Isolate.run(
        () => processRange(range.start, range.length),
      ).then(
        (value) {
          locations.add(value.min);
          print('processed range $i');
        },
      ),
    );
  }
  await Future.wait(futures);

  print(locations.min);
}

class AlmanacMap {
  final List<MapRange> ranges;

  AlmanacMap(this.ranges);

  factory AlmanacMap.fromString(String string) {
    return AlmanacMap(
      string.split('\n').map(MapRange.fromString).toList(),
    );
  }

  int map(int input) {
    final range = ranges.firstWhereOrNull((e) => e.source <= input && input <= e.source + e.length);
    if (range != null) {
      return range.destination + (input - range.source);
    }

    return input;
  }
}

class MapRange {
  final int destination;
  final int source;
  final int length;

  MapRange({
    required this.destination,
    required this.source,
    required this.length,
  });

  factory MapRange.fromString(String string) {
    final ints = string.split(' ').map(int.tryParse).nonNulls.toList();
    if (ints.length != 3) throw Exception('invalid map range');

    return MapRange(
      destination: ints.first,
      source: ints[1],
      length: ints[2],
    );
  }
}

const testInput = '''
seeds: 79 14 55 13

seed-to-soil map:
50 98 2
52 50 48

soil-to-fertilizer map:
0 15 37
37 52 2
39 0 15

fertilizer-to-water map:
49 53 8
0 11 42
42 0 7
57 7 4

water-to-light map:
88 18 7
18 25 70

light-to-temperature map:
45 77 23
81 45 19
68 64 13

temperature-to-humidity map:
0 69 1
1 0 69

humidity-to-location map:
60 56 37
56 93 4
''';

const input = '''
seeds: 629551616 310303897 265998072 58091853 3217788227 563748665 2286940694 820803307 1966060902 108698829 190045874 3206262 4045963015 223661537 1544688274 293696584 1038807941 31756878 1224711373 133647424

seed-to-soil map:
3809825462 2725979505 339457863
3359244708 2085610478 450580754
652041572 2536191232 189788273
841829845 3346349446 343599367
1408035723 73701258 732851393
2140887116 3689948813 88205018
0 3778153831 371129494
2953980724 0 73701258
3027681982 1754047752 331562726
2229092134 1029159162 724888590
1185429212 806552651 222606511
371129494 3065437368 280912078

soil-to-fertilizer map:
201390752 0 263005475
772560454 263005475 186665885
3597849741 3228095269 216867970
959226339 951560560 85171934
2882237029 3813801625 34286208
0 586356609 16090261
1460387186 1189054013 136970257
2511361703 2581174071 147006778
201110502 1477157137 280250
3582774663 3444963239 15075078
2073881675 2245158204 30510333
3127914126 3163440286 64654983
1724767985 602446870 349113690
1597357443 1036732494 127410542
1044398273 1164143036 24910977
635875205 449671360 136685249
2916523237 2728180849 211390889
1069309250 1854080268 391077936
167223128 1820192894 33887374
4168481019 2454687794 126486277
3496254979 4048626015 86519684
2454687794 4238293387 56673909
2104392008 1648916365 171276529
3814717711 3460038317 353763308
464396227 1477437387 171478978
2658368481 2939571738 223868548
16090261 1326024270 151132867
3393107291 4135145699 103147688
3192569109 3848087833 200538182

fertilizer-to-water map:
357701033 441924316 54941059
2047098412 1574732688 106451110
2414997091 2961420861 217583761
3647103220 3202843177 147888878
1781607871 3397471081 265490541
433955285 629676938 29320532
3280739425 2494455782 366363795
2818710889 1426835569 147897119
1120892574 3179004622 23838555
1539573533 3662961622 195295312
3794992098 1820059317 63264836
0 84223283 357701033
1144731129 1702496991 117562326
2153549522 2046878176 261447569
593734757 726830618 239035306
987137385 83279657 943626
2966608008 0 83279657
1734868845 3350732055 46739026
1438972249 2860819577 100601284
2632580852 2308325745 186130037
1262293455 965865924 108845646
412642092 1681183798 21313193
472462518 1305563330 121272239
988081011 496865375 132811563
463275817 2037691475 9186701
3049887665 1074711570 230851760
832770063 1883324153 154367322
1371139101 658997470 67833148

water-to-light map:
4062286509 3839153068 91029970
1610728246 3827168971 11474903
2753947407 2725849236 1101319735
2525484879 1829977386 228462528
657837215 1095779595 241604827
1895347620 1337384422 492592964
1425623249 4009599599 185104997
2446068318 3930183038 79416561
1894838426 3838643874 509194
2389619503 896001044 56448815
3855267142 2058439914 207019367
1187459420 657837215 238163829
1622203149 2467395620 172372577
2387940584 952449859 1678919
985523081 2265459281 201936339
4153316479 954128778 141650817
1794575726 4194704596 100262700
899442042 2688664470 37184766
936626808 2639768197 48896273

light-to-temperature map:
0 2682471120 43545350
2829609407 2423668531 227914183
3685065657 3821208881 65673550
1319277847 0 33132672
818263707 3091863377 5216721
3144636417 670795080 1340457
1352410519 895535914 570572224
2709351136 1662268878 120258271
115643652 2726016470 93054822
455333494 1538206440 124062438
3839611769 4030334543 30664857
3750739207 4258515305 36451991
2070721515 33132672 155555065
3132740473 2067641423 5192544
4147162986 3685065657 58311172
4278703737 3743376829 16263559
1070098598 2174489282 249179249
716608392 2072833967 101655315
43545350 1466108138 72098302
3057523590 3016646494 75216883
2700979566 887164344 8371570
4205474158 4060999400 73229579
2226276580 188687737 474702986
1971879519 1968799427 98841996
3931845119 4134228979 124286326
579395932 2819071292 137212460
3137933017 672135537 6703400
1062694241 663390723 7404357
3787191198 3886882431 52420571
269061216 1782527149 186272278
1031805835 2651582714 30888406
823480428 678838937 208325407
3870276626 3759640388 61568493
4056131445 3939303002 91031541
1922982743 3097080098 48896776
208698474 2956283752 60362742

temperature-to-humidity map:
219529182 731674447 232727899
2748076784 2771987989 46463882
2514344851 4061235363 233731933
0 1369964423 219529182
452257081 362359049 21789881
4243457964 2720478657 51509332
3085663754 3109574959 64704581
1639319644 384148930 347525517
3150368335 3626166922 251414834
1986845161 0 139120377
1382707786 1339581093 30383330
1413091116 1113352565 226228528
2794540666 2818451871 291123088
2125965538 338187591 24171458
474046962 139120377 157229612
2361125570 1100881680 12470885
631276574 296349989 41837602
3401783169 3428035243 198131679
3989702261 3174279540 253755703
2224646236 964402346 136479334
2150136996 2299087215 74509240
3806048654 3877581756 183653607
3599914848 2514344851 206133806
673114176 1589493605 709593610

humidity-to-location map:
4029426902 1202474782 191291587
2764446301 708692227 493782555
2188304413 3350514524 33021460
3318755823 4213528230 67155117
2000392671 620732246 87959981
3754724301 3075811923 274702601
3258228856 1393766369 60526967
2088352652 4113576469 99951761
363515622 1849258760 614077493
1213242541 342257124 11129119
1733046668 353386243 267346003
1224371660 4280683347 14283949
2577070088 2888435710 187376213
4220718489 2832149614 56286096
324294413 1810037551 39221209
3385910940 2463336253 368813361
977593115 3383535984 235649426
1238655609 3619185410 494391059
4277004585 324294413 17962711
2221325873 1454293336 355744215
''';
