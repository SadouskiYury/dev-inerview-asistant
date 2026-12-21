import test from "node:test"
import assert from "node:assert/strict"
import { registerHooks } from "node:module"

registerHooks({
  resolve(name, context, next) {
    if (name === "@hotwired/stimulus") return { url: "data:text/javascript,export class Controller {}", shortCircuit: true }
    return next(name, context)
  }
})
const { default: Quiz } = await import("../../app/javascript/controllers/quiz_controller.js")
const { default: Interview } = await import("../../app/javascript/controllers/interview_controller.js")

test("quiz posts selections in order and can retry a failed write", async t => {
  const button = {}, status = {}
  globalThis.document = { querySelector: () => null }
  const quiz = Object.assign(new Quiz(), {
    element: { querySelector: key => key === "[data-sync]" ? status : button },
    labelsValue: {}, queue: Promise.resolve(), keyValue: "interview-prep:ruby:3", token: "test",
    results: { 0: { selected: [1] } }, render() {}
  })
  const requests = []
  t.mock.method(globalThis, "fetch", async (path, request) => {
    assert.equal(path, "/study/attempts")
    requests.push(JSON.parse(request.body))
    return { ok: requests.length !== 2, json: async () => [false, true] }
  })
  quiz.importProgress()
  quiz.results[1] = { selected: [0,2] }
  quiz.importProgress()
  await quiz.queue
  assert.equal(button.hidden, false)
  quiz.importProgress()
  await quiz.queue
  assert.deepEqual(requests.map(r => r.rows.length), [1,2,2])
  assert.deepEqual(requests[2], { slug: "ruby", version: 3, token: "test", rows: [[1],[0,2]] })
  assert.equal(quiz.results[0].correct, false)
  assert.equal(button.hidden, true)
})

test("microphone starts only on click and releases tracks without uploading", async t => {
  let stopped = 0, requests = 0
  t.mock.method(globalThis, "fetch", () => { throw Error("unexpected upload") })
  Object.defineProperty(navigator, "mediaDevices", { configurable: true, value: {
    async getUserMedia() {
      requests++
      return { getTracks: () => [{ stop: () => stopped++ }] }
    }
  } })
  globalThis.MediaRecorder = class {
    start() { this.state = "recording" }
    stop() {
      this.state = "inactive"
      this.ondataavailable({ data: new Blob(["abc"]) })
      this.onstop()
    }
  }
  const controller = Object.assign(new Interview(), { element: { isConnected: true }, playerTarget: {}, statusTarget: {} })
  controller.connect()
  assert.equal(requests, 0)
  await controller.start()
  controller.stop()
  assert.equal(stopped, 1)
  assert.equal(controller.blob.size, 3)
  assert.equal(fetch.mock.callCount(), 0)
  controller.disconnect()
})

test("two follow-ups send only the explicit reply", async t => {
  const history = []
  globalThis.document = { createElement: () => ({}), querySelector: () => null }
  const controller = Object.assign(new Interview(), {
    idValue: "b-20", replyTarget: {}, historyTarget: { append: line => history.push(line.textContent) }, statusTarget: {}
  })
  controller.connect()
  t.mock.method(globalThis, "fetch", async (_, request) => {
    assert.deepEqual(JSON.parse(request.body), { id: "b-20", consent: true, reply: "hello" })
    return { ok: true, json: async () => ({ question: "Why?" }) }
  })
  const button = {}
  for (let i = 0; i < 3; i++) {
    controller.replyTarget.value = "hello"
    await controller.ask({ currentTarget: button })
  }
  assert.equal(history.length, 2)
  assert.equal(button.disabled, true)
})
