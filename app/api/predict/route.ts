import { type NextRequest, NextResponse } from "next/server"

// Mock prediction function - in a real app, this would call your Python model
function mockPredict(text: string) {
  // Simple heuristic-based mock prediction
  const wordCount = text.split(/\s+/).length
  const exclamationCount = (text.match(/!/g) || []).length
  const capitalRatio = ((text.match(/[A-Z]/g) || []).length / text.length) * 100

  // Mock sentiment analysis (simplified)
  const positiveWords = ["great", "amazing", "wonderful", "excellent", "fantastic"]
  const negativeWords = ["terrible", "awful", "horrible", "disaster", "crisis"]

  let sentimentScore = 0
  const words = text.toLowerCase().split(/\s+/)

  words.forEach((word) => {
    if (positiveWords.includes(word)) sentimentScore += 0.1
    if (negativeWords.includes(word)) sentimentScore -= 0.1
  })

  // Simple fake news indicators
  let fakeScore = 0

  // Too many exclamation marks
  if (exclamationCount > 3) fakeScore += 0.2

  // Too many capital letters
  if (capitalRatio > 15) fakeScore += 0.3

  // Very short or very long articles
  if (wordCount < 50 || wordCount > 2000) fakeScore += 0.1

  // Extreme sentiment
  if (Math.abs(sentimentScore) > 0.5) fakeScore += 0.2

  // Keywords that might indicate fake news
  const suspiciousWords = ["shocking", "unbelievable", "secret", "they dont want you to know"]
  const lowerText = text.toLowerCase()
  suspiciousWords.forEach((word) => {
    if (lowerText.includes(word)) fakeScore += 0.15
  })

  const isFake = fakeScore > 0.4
  const confidence = Math.min(0.95, Math.max(0.55, isFake ? 0.5 + fakeScore : 0.9 - fakeScore))

  return {
    label: isFake ? "FAKE" : "REAL",
    confidence: confidence,
    features: {
      word_count: wordCount,
      exclamation_count: exclamationCount,
      capital_ratio: capitalRatio,
      sentiment_score: sentimentScore,
      fake_score: fakeScore,
    },
  }
}

export async function POST(request: NextRequest) {
  try {
    const { text } = await request.json()

    if (!text || typeof text !== "string") {
      return NextResponse.json({ error: "Text is required" }, { status: 400 })
    }

    if (text.length < 10) {
      return NextResponse.json({ error: "Text is too short for analysis" }, { status: 400 })
    }

    // In a real application, you would call your Python model here
    // For now, we'll use a mock prediction
    const prediction = mockPredict(text)

    return NextResponse.json(prediction)
  } catch (error) {
    console.error("Prediction error:", error)
    return NextResponse.json({ error: "Internal server error" }, { status: 500 })
  }
}
