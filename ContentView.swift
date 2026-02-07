import SwiftUI
import Combine
//This is a swift playground APP for science olympiad codebuster practice, covers Atbash, Caesar, Aristocrat and Affine. 

// MARK: - MAIN VIEW
struct ContentView: View {
    @State private var affineA: Int = [3, 5, 7, 9, 11, 15, 17, 19, 21, 23].randomElement() ?? 3
    @State private var affineB: Int = Int.random(in: 0...25)
    // MARK: - core data (@State)
    @State private var plainText: String = ""
    @State private var cipherText: String = ""
    @State private var mapping: [Character: Character] = [:]
    @State private var originalMap: [Character: Character] = [:]
    @State private var selectedCipherChar: Character? = nil
    @State private var currentMode: String = "Aristocrat"
    @State private var frequencies: [Character: Int] = [:]
    @State private var showInfo = false
    
    @State private var showCongrats = false
    @State private var timeElapsed: Int = 0
    @State private var isTimerRunning: Bool = false
    @State private var timer: AnyCancellable? = nil
    
    func refreshAffine() {
        affineA = [3, 5, 7, 9, 11, 15, 17, 19, 21, 23].randomElement() ?? 3
        affineB = Int.random(in: 0...25)
    }
    
    let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    let plainTexts: [String] = [ // 10 examples, can expand as needed.
        "SCIENCE OLYMPIAD CODEBUSTER PRACTICE",
        "CRYPTOGRAPHY IS THE STUDY OF SECURE COMMUNICATIONS",
        "SWIFT IS A POWERFUL AND INTUITIVE PROGRAMMING LANGUAGE",
        "THE QUICK BROWN FOX JUMPS OVER THE LAZY DOG",
        "CODEBUSTING REQUIRES PATIENCE AND LOGIC SKILLS",
        "VICTORY BELONGS TO THE MOST PERSEVERING",
        "SUCCESS IS NOT FINAL FAILURE IS NOT FATAL IT IS THE COURAGE TO CONTINUE THAT COUNTS",
        "AN ARISTOCRAT CIPHER SUBSTITUTES EACH LETTER CONSISTENTLY",
        "ATBASH REVERSES THE ALPHABETIC ORDER",
        "CAESAR SHIFTS LETTERS BY A FIXED AMOUNT"
    ]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                // subject, info and timer
                HStack {
                    Text("Science Olympiad CodeBuster")
                        .font(.title2)
                        .bold()
                    Button {
                        showInfo = true
                    } label: {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                    }
                    .popover(isPresented: $showInfo) {
                        InfoView()
                    }
                    
                    Spacer()
                    timerView
                }
                
                HStack {
                    Button("Atbash") { generateAtbash() }
                    Button("Aristocrat") { generateAristocrat() }
                    Button("Caesar") { generateCaesar(shift: 3) }
                    Button("Affine") { 
                        refreshAffine()
                        generateAffine(a: affineA, b: affineB) 
                    }
                }
                .buttonStyle(.borderedProminent)
                
                Divider()
                encodedView
                Divider()
                azMappingView
                Divider()
                letterKeyboard
                
                Button("RESTART") { mapping = [:] }
                    .padding(.top)
            }
            .padding()
        }
        .onAppear {
            generateAristocrat()
        }
        
        .overlay(
            Group {
                if showCongrats {
                    Text("🎉 Congratulations! 🎉")
                        .font(.title)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(10)
                        .shadow(radius: 10)
                        .transition(.scale)
                }
            }
        )
        .animation(.easeInOut, value: showCongrats)
    }
    
    var timerView: some View {
        HStack {
            if isTimerRunning {
                Text(String(format: "%02d:%02d", timeElapsed / 60, timeElapsed % 60))
                    .font(.headline)
                    .foregroundColor(.blue)
            } else {
                Button("Start Timer") {
                    startTimer()
                }
                .buttonStyle(.bordered)
            }
        }
    }
    
    func startTimer() {
        isTimerRunning = true
        timeElapsed = 0
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { _ in
            timeElapsed += 1
        }
    }
    
    func stopTimer() {
        timer?.cancel()
        timer = nil
        isTimerRunning = false
    }
    
    func selectRandomPlainText() {
        if let randomText = plainTexts.randomElement() {
            plainText = randomText
        }
    }
    
    func handleKey(_ letter: Character) {
        guard let selected = selectedCipherChar else { return }
        mapping[selected] = letter
        checkSolved()
    }
    
    func checkSolved() {
        var isSolved = true
        for ch in cipherText where ch.isLetter {
            guard let correctPlainChar = originalMap.first(where: { $0.value == ch })?.key else {
                isSolved = false
                break
            }
            if mapping[ch] != correctPlainChar {
                isSolved = false
                break
            }
        }
        
        if isSolved && !showCongrats && isTimerRunning {
            stopTimer()
            showCongrats = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                showCongrats = false
            }
        }
    }
    
    var encodedView: some View {
        VStack(alignment: .leading) {
            Text("Cipher Text (Click each letter to decode)")
                .font(.caption).foregroundColor(.gray)
            
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(25)), count: 12), spacing: 10) {
                ForEach(Array(cipherText.enumerated()), id: \.offset) { i, ch in
                    VStack(spacing: 2) {
                        Text(String(ch))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(selectedCipherChar == ch ? .blue : .primary)
                        
                        if ch.isLetter {
                            Text(mapping[ch].map { String($0) } ?? "")
                                .frame(width: 25, height: 25)
                                .background(selectedCipherChar == ch ? Color.yellow.opacity(0.4) : Color.gray.opacity(0.1))
                                .cornerRadius(4)
                                .onTapGesture { selectedCipherChar = ch }
                        } else {
                            Text(String(ch))
                                .frame(width: 25, height: 25)
                        }
                    }
                }
            }
        }
    }
    
    var azMappingView: some View {
        VStack(alignment: .leading) {
            if currentMode == "Affine" {
                Text("A - Z Mapping Table (\(currentMode) Mode): **a=\(affineA)**, **b=\(affineB)**)")
                    .font(.caption).foregroundColor(.gray)
            }
            else {
                Text("A - Z Mapping Table (\(currentMode) Mode)")
                    .font(.caption).foregroundColor(.gray)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 13), spacing: 8) {
                ForEach(letters, id: \.self) { l in
                    VStack(spacing: 4) {
                        Group {
                            if currentMode == "Aristocrat" {
                                Text("\(frequencies[l, default: 0])")
                                    .font(.system(size: 10))
                                    .foregroundColor(.red)
                            } else if currentMode == "Affine" {
                                let index = Int(l.asciiValue ?? 65) - 65
                                Text("\(index)")
                                    .font(.system(size: 10))
                                    .foregroundColor(.blue)
                            } else {
                                Text(" ")
                                    .font(.system(size: 10))
                            }
                        }
                        
                        Text(String(l))
                            .font(.caption)
                            .fontWeight(.bold)
                        
                        Text(mapping[l].map { String($0) } ?? "")
                            .frame(width: 24, height: 24)
                            .background(selectedCipherChar == l ? Color.yellow : Color.blue.opacity(0.15))
                            .cornerRadius(4)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(selectedCipherChar == l ? Color.orange : Color.clear, lineWidth: 2)
                            )
                    }
                    .onTapGesture {
                        selectedCipherChar = l
                    }
                }
            }
        }
    }
    
    var letterKeyboard: some View {
        VStack {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 9), spacing: 8) {
                ForEach(letters, id: \.self) { letter in
                    Button {
                        handleKey(letter)
                    } label: {
                        Text(String(letter))
                            .frame(maxWidth: .infinity, minHeight: 35)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
                
                Button {
                    if let sel = selectedCipherChar { mapping[sel] = nil }
                } label: {
                    Image(systemName: "delete.left")
                        .frame(maxWidth: .infinity, minHeight: 35)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
            }
        }
    }
    
    func updateFrequencies() {
        var counts: [Character: Int] = [:]
        for ch in cipherText where ch.isLetter {
            counts[ch, default: 0] += 1
        }
        frequencies = counts
    }
    
    
    func generateAristocrat() {
        currentMode = "Aristocrat"
        stopTimer()
        selectRandomPlainText()
        mapping = [:]; showCongrats = false
        let shuffled = letters.shuffled()
        originalMap = Dictionary(uniqueKeysWithValues: zip(letters, shuffled))
        cipherText = plainText.map { $0.isLetter ? originalMap[$0]! : $0 }.map(String.init).joined()
        updateFrequencies()
    }
    
    func generateAtbash() {
        currentMode = "Atbash"
        stopTimer()
        selectRandomPlainText()
        mapping = [:]; showCongrats = false
        originalMap = [:]
        for (i, l) in letters.enumerated() { originalMap[l] = letters[25 - i] }
        cipherText = plainText.map { $0.isLetter ? originalMap[$0]! : $0 }.map(String.init).joined()
    }
    
    func generateCaesar(shift: Int) {
        currentMode = "Caesar"
        stopTimer()
        selectRandomPlainText()
        mapping = [:]; showCongrats = false
        originalMap = [:]
        for (i, l) in letters.enumerated() { originalMap[l] = letters[(i + shift) % 26] }
        cipherText = plainText.map { $0.isLetter ? originalMap[$0]! : $0 }.map(String.init).joined()
    }
    
    func generateAffine(a: Int, b: Int) {
        currentMode = "Affine"
        stopTimer()
        selectRandomPlainText()
        mapping = [:]; showCongrats = false
        originalMap = [:]
        for i in 0..<26 {
            let mapped = (a * i + b) % 26
            originalMap[letters[i]] = letters[mapped]
        }
        cipherText = plainText.map { $0.isLetter ? originalMap[$0]! : $0 }.map(String.init).joined()
    }
}

struct InfoView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                Text("Information")
                    .font(.headline)
                
                Text("""
        **Science Olympiad** is an academic team competition for middle/high school students, where they solve challenging problems and compete in science, engineering, and technology events.
        """)
                
                Text("""
        **Codebusters** is one of the events where students decode and analyze classical ciphers using logic, pattern recognition, and cryptography skills.
        """)
                
                (Text("**Atbash:** A substitution cipher that maps each letter to its reverse in the alphabet (A<->Z, B<->Y). \n")
                 + Text("Level: Easy").foregroundColor(.green).bold())
                
                (Text("**Caesar:** A shift cipher that replaces each letter by shifting it a fixed number of positions in the alphabet. \n")
                 + Text("Level: Easy").foregroundColor(.green).bold())
                
                (Text("**Aristocrat:** A monoalphabetic substitution cipher with spaces preserved. \n")
                 + Text("Level: Hard").foregroundColor(.red).bold())
                
                (Text("**Affine:** A cipher that encrypts letters using a mathematical formula (ax + b) mod 26. \n")
                 + Text("Level: Medium").foregroundColor(.orange).bold())
                
                Text("Enjoy!")
                    .font(.body)
            }
        }
        .frame(maxWidth: 500)
        .presentationCompactAdaptation(.popover)
    }
}

