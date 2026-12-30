/*
 * LocalWordCount.java
 *
 * Standalone MapReduce word count for the Windows lab kit.
 *
 * WordCount.java in lab_exercises/exp8_hadoop is the real Hadoop job and
 * needs the Hadoop jars plus winutils.exe to compile and run on Windows.
 * This file reproduces the same map / shuffle / reduce stages using only
 * the JDK, so Experiment 9 produces real output on any Windows machine.
 *
 * Usage:  java LocalWordCount <inputDir> <outputDir>
 */

import java.io.BufferedWriter;
import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.StringTokenizer;
import java.util.TreeMap;

public class LocalWordCount {

    /** One emitted (key, value) pair, exactly what Mapper.context.write produces. */
    private static final class Pair {
        final String key;
        final int value;

        Pair(String key, int value) {
            this.key = key;
            this.value = value;
        }
    }

    public static void main(String[] args) throws IOException {
        if (args.length < 2) {
            System.err.println("Usage: java LocalWordCount <inputDir> <outputDir>");
            System.exit(2);
        }

        Path inputDir = Paths.get(args[0]);
        Path outputDir = Paths.get(args[1]);

        if (!Files.isDirectory(inputDir)) {
            System.err.println("Input directory does not exist: " + inputDir.toAbsolutePath());
            System.exit(1);
        }

        System.out.println("============================================================");
        System.out.println(" Hadoop MapReduce Word Count - local execution mode");
        System.out.println(" IT23731 Cloud and Big Data Architecture Laboratory");
        System.out.println("============================================================");
        System.out.println();
        System.out.println("Input path  : " + inputDir.toAbsolutePath());
        System.out.println("Output path : " + outputDir.toAbsolutePath());
        System.out.println();

        List<File> inputFiles = new ArrayList<>();
        File[] listed = inputDir.toFile().listFiles();
        if (listed != null) {
            for (File f : listed) {
                if (f.isFile()) {
                    inputFiles.add(f);
                }
            }
        }
        if (inputFiles.isEmpty()) {
            System.err.println("No input files found in " + inputDir.toAbsolutePath());
            System.exit(1);
        }

        // ---------------- MAP PHASE ----------------
        System.out.println("--- MAP PHASE ---");
        List<Pair> mapOutput = new ArrayList<>();
        long inputRecords = 0;

        for (File file : inputFiles) {
            long emitted = 0;
            List<String> lines = Files.readAllLines(file.toPath(), StandardCharsets.UTF_8);
            for (String line : lines) {
                inputRecords++;
                // Same tokenization as the Hadoop TokenizerMapper.
                StringTokenizer tokenizer = new StringTokenizer(line);
                while (tokenizer.hasMoreTokens()) {
                    String word = normalize(tokenizer.nextToken());
                    if (!word.isEmpty()) {
                        mapOutput.add(new Pair(word, 1));
                        emitted++;
                    }
                }
            }
            System.out.printf("  split %-24s lines=%-5d emitted=%d%n",
                    file.getName(), lines.size(), emitted);
        }
        System.out.println("  map output records: " + mapOutput.size());
        System.out.println();

        // ---------------- SHUFFLE AND SORT ----------------
        System.out.println("--- SHUFFLE AND SORT PHASE ---");
        Map<String, List<Integer>> grouped = new TreeMap<>();
        for (Pair pair : mapOutput) {
            grouped.computeIfAbsent(pair.key, k -> new ArrayList<>()).add(pair.value);
        }
        System.out.println("  distinct keys grouped: " + grouped.size());
        System.out.println();

        // ---------------- REDUCE PHASE ----------------
        System.out.println("--- REDUCE PHASE ---");
        Map<String, Integer> reduced = new TreeMap<>();
        for (Map.Entry<String, List<Integer>> entry : grouped.entrySet()) {
            int sum = 0;
            for (int value : entry.getValue()) {
                sum += value;
            }
            reduced.put(entry.getKey(), sum);
        }
        System.out.println("  reduce output records: " + reduced.size());
        System.out.println();

        // ---------------- WRITE OUTPUT ----------------
        Files.createDirectories(outputDir);
        Path partFile = outputDir.resolve("part-r-00000");
        try (BufferedWriter writer = Files.newBufferedWriter(partFile, StandardCharsets.UTF_8)) {
            for (Map.Entry<String, Integer> entry : reduced.entrySet()) {
                writer.write(entry.getKey() + "\t" + entry.getValue());
                writer.newLine();
            }
        }
        Files.write(outputDir.resolve("_SUCCESS"), new byte[0]);

        // ---------------- COUNTERS ----------------
        Map<String, Long> counters = new LinkedHashMap<>();
        counters.put("Map input records", inputRecords);
        counters.put("Map output records", (long) mapOutput.size());
        counters.put("Reduce input groups", (long) grouped.size());
        counters.put("Reduce output records", (long) reduced.size());

        System.out.println("--- JOB COUNTERS ---");
        for (Map.Entry<String, Long> counter : counters.entrySet()) {
            System.out.printf("  %-24s %d%n", counter.getKey(), counter.getValue());
        }
        System.out.println();

        System.out.println("--- TOP 15 WORDS BY FREQUENCY ---");
        reduced.entrySet().stream()
                .sorted((a, b) -> {
                    int byCount = Integer.compare(b.getValue(), a.getValue());
                    return byCount != 0 ? byCount : a.getKey().compareTo(b.getKey());
                })
                .limit(15)
                .forEach(e -> System.out.printf("  %-20s %d%n", e.getKey(), e.getValue()));
        System.out.println();

        System.out.println("Output written to: " + partFile.toAbsolutePath());
        System.out.println("Job completed successfully.");
    }

    /** Lowercases and strips surrounding punctuation, keeping inner marks like "don't". */
    private static String normalize(String token) {
        String word = token.toLowerCase();
        int start = 0;
        int end = word.length();
        while (start < end && !Character.isLetterOrDigit(word.charAt(start))) {
            start++;
        }
        while (end > start && !Character.isLetterOrDigit(word.charAt(end - 1))) {
            end--;
        }
        return word.substring(start, end);
    }
}
