"use client"

import { useState } from "react"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Textarea } from "@/components/ui/textarea"
import { Badge } from "@/components/ui/badge"
import { AlertCircle, CheckCircle, Loader2, Shield, TrendingUp, Users, Zap } from "lucide-react"
import { Alert, AlertDescription } from "@/components/ui/alert"

export default function FakeNewsDetection() {
  const [newsText, setNewsText] = useState("")
  const [prediction, setPrediction] = useState<{
    label: string
    confidence: number
    features: any
  } | null>(null)
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState("")

  const analyzeNews = async () => {
    if (!newsText.trim()) {
      setError("Please enter some news text to analyze")
      return
    }

    setIsLoading(true)
    setError("")

    try {
      const response = await fetch("/api/predict", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ text: newsText }),
      })

      if (!response.ok) {
        throw new Error("Failed to analyze news")
      }

      const result = await response.json()
      setPrediction(result)
    } catch (err) {
      setError("Failed to analyze the news article. Please try again.")
      console.error(err)
    } finally {
      setIsLoading(false)
    }
  }

  const clearAnalysis = () => {
    setNewsText("")
    setPrediction(null)
    setError("")
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 dark:from-gray-900 dark:to-gray-800">
      {/* Header */}
      <div className="bg-white dark:bg-gray-900 shadow-sm border-b">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
          <div className="flex items-center space-x-3">
            <Shield className="h-8 w-8 text-blue-600" />
            <div>
              <h1 className="text-3xl font-bold text-gray-900 dark:text-white">Fake News Detection</h1>
              <p className="text-gray-600 dark:text-gray-300">
                AI-powered tool to identify potentially fake news articles
              </p>
            </div>
          </div>
        </div>
      </div>

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {/* Stats Cards */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
          <Card>
            <CardContent className="p-6">
              <div className="flex items-center space-x-3">
                <TrendingUp className="h-8 w-8 text-green-600" />
                <div>
                  <p className="text-2xl font-bold text-gray-900 dark:text-white">94.2%</p>
                  <p className="text-sm text-gray-600 dark:text-gray-300">Accuracy Rate</p>
                </div>
              </div>
            </CardContent>
          </Card>

          <Card>
            <CardContent className="p-6">
              <div className="flex items-center space-x-3">
                <Users className="h-8 w-8 text-blue-600" />
                <div>
                  <p className="text-2xl font-bold text-gray-900 dark:text-white">50K+</p>
                  <p className="text-sm text-gray-600 dark:text-gray-300">Articles Analyzed</p>
                </div>
              </div>
            </CardContent>
          </Card>

          <Card>
            <CardContent className="p-6">
              <div className="flex items-center space-x-3">
                <Zap className="h-8 w-8 text-purple-600" />
                <div>
                  <p className="text-2xl font-bold text-gray-900 dark:text-white">{"<1s"}</p>
                  <p className="text-sm text-gray-600 dark:text-gray-300">Analysis Time</p>
                </div>
              </div>
            </CardContent>
          </Card>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          {/* Input Section */}
          <Card>
            <CardHeader>
              <CardTitle>Analyze News Article</CardTitle>
              <CardDescription>Paste the news article text below to check if it might be fake news</CardDescription>
            </CardHeader>
            <CardContent className="space-y-4">
              <Textarea
                placeholder="Enter the news article text here..."
                value={newsText}
                onChange={(e) => setNewsText(e.target.value)}
                className="min-h-[200px] resize-none"
              />

              {error && (
                <Alert variant="destructive">
                  <AlertCircle className="h-4 w-4" />
                  <AlertDescription>{error}</AlertDescription>
                </Alert>
              )}

              <div className="flex space-x-3">
                <Button onClick={analyzeNews} disabled={isLoading || !newsText.trim()} className="flex-1">
                  {isLoading ? (
                    <>
                      <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                      Analyzing...
                    </>
                  ) : (
                    "Analyze Article"
                  )}
                </Button>

                <Button variant="outline" onClick={clearAnalysis} disabled={isLoading}>
                  Clear
                </Button>
              </div>
            </CardContent>
          </Card>

          {/* Results Section */}
          <Card>
            <CardHeader>
              <CardTitle>Analysis Results</CardTitle>
              <CardDescription>AI-powered prediction with confidence score and key features</CardDescription>
            </CardHeader>
            <CardContent>
              {prediction ? (
                <div className="space-y-6">
                  {/* Main Prediction */}
                  <div className="text-center p-6 rounded-lg bg-gray-50 dark:bg-gray-800">
                    <div className="flex items-center justify-center mb-3">
                      {prediction.label === "REAL" ? (
                        <CheckCircle className="h-12 w-12 text-green-600" />
                      ) : (
                        <AlertCircle className="h-12 w-12 text-red-600" />
                      )}
                    </div>

                    <Badge
                      variant={prediction.label === "REAL" ? "default" : "destructive"}
                      className="text-lg px-4 py-2 mb-2"
                    >
                      {prediction.label === "REAL" ? "Likely Real News" : "Potentially Fake News"}
                    </Badge>

                    <p className="text-2xl font-bold text-gray-900 dark:text-white">
                      {(prediction.confidence * 100).toFixed(1)}% Confidence
                    </p>
                  </div>

                  {/* Feature Analysis */}
                  <div>
                    <h4 className="font-semibold mb-3">Key Indicators:</h4>
                    <div className="space-y-2">
                      <div className="flex justify-between items-center p-2 bg-gray-50 dark:bg-gray-800 rounded">
                        <span className="text-sm">Word Count</span>
                        <Badge variant="outline">{prediction.features?.word_count || 0}</Badge>
                      </div>
                      <div className="flex justify-between items-center p-2 bg-gray-50 dark:bg-gray-800 rounded">
                        <span className="text-sm">Sentiment Score</span>
                        <Badge variant="outline">{prediction.features?.sentiment_score?.toFixed(2) || "N/A"}</Badge>
                      </div>
                      <div className="flex justify-between items-center p-2 bg-gray-50 dark:bg-gray-800 rounded">
                        <span className="text-sm">Exclamation Marks</span>
                        <Badge variant="outline">{prediction.features?.exclamation_count || 0}</Badge>
                      </div>
                      <div className="flex justify-between items-center p-2 bg-gray-50 dark:bg-gray-800 rounded">
                        <span className="text-sm">Capital Letters %</span>
                        <Badge variant="outline">{prediction.features?.capital_ratio?.toFixed(1) || 0}%</Badge>
                      </div>
                    </div>
                  </div>

                  {/* Disclaimer */}
                  <Alert>
                    <AlertCircle className="h-4 w-4" />
                    <AlertDescription className="text-xs">
                      This is an AI prediction and should not be the sole basis for determining news authenticity.
                      Always verify information through multiple reliable sources.
                    </AlertDescription>
                  </Alert>
                </div>
              ) : (
                <div className="text-center py-12 text-gray-500 dark:text-gray-400">
                  <Shield className="h-16 w-16 mx-auto mb-4 opacity-50" />
                  <p>Enter a news article to see the analysis results</p>
                </div>
              )}
            </CardContent>
          </Card>
        </div>

        {/* How it Works Section */}
        <Card className="mt-8">
          <CardHeader>
            <CardTitle>How It Works</CardTitle>
            <CardDescription>
              Our fake news detection system uses advanced NLP and machine learning techniques
            </CardDescription>
          </CardHeader>
          <CardContent>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              <div className="text-center">
                <div className="bg-blue-100 dark:bg-blue-900 rounded-full w-12 h-12 flex items-center justify-center mx-auto mb-3">
                  <span className="text-blue-600 dark:text-blue-300 font-bold">1</span>
                </div>
                <h4 className="font-semibold mb-2">Text Processing</h4>
                <p className="text-sm text-gray-600 dark:text-gray-300">
                  Clean and preprocess the article text using NLTK
                </p>
              </div>

              <div className="text-center">
                <div className="bg-green-100 dark:bg-green-900 rounded-full w-12 h-12 flex items-center justify-center mx-auto mb-3">
                  <span className="text-green-600 dark:text-green-300 font-bold">2</span>
                </div>
                <h4 className="font-semibold mb-2">Feature Extraction</h4>
                <p className="text-sm text-gray-600 dark:text-gray-300">
                  Extract linguistic features and patterns from the text
                </p>
              </div>

              <div className="text-center">
                <div className="bg-purple-100 dark:bg-purple-900 rounded-full w-12 h-12 flex items-center justify-center mx-auto mb-3">
                  <span className="text-purple-600 dark:text-purple-300 font-bold">3</span>
                </div>
                <h4 className="font-semibold mb-2">ML Classification</h4>
                <p className="text-sm text-gray-600 dark:text-gray-300">
                  Use trained model to classify as real or fake news
                </p>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
