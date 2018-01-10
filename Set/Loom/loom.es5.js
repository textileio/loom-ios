!function(global){"use strict";var undefined,Op=Object.prototype,hasOwn=Op.hasOwnProperty,$Symbol="function"==typeof Symbol?Symbol:{},iteratorSymbol=$Symbol.iterator||"@@iterator",asyncIteratorSymbol=$Symbol.asyncIterator||"@@asyncIterator",toStringTagSymbol=$Symbol.toStringTag||"@@toStringTag",inModule="object"==typeof module,runtime=global.regeneratorRuntime;if(runtime)inModule&&(module.exports=runtime);else{(runtime=global.regeneratorRuntime=inModule?module.exports:{}).wrap=wrap;var GenStateSuspendedStart="suspendedStart",GenStateSuspendedYield="suspendedYield",GenStateExecuting="executing",GenStateCompleted="completed",ContinueSentinel={},IteratorPrototype={};IteratorPrototype[iteratorSymbol]=function(){return this};var getProto=Object.getPrototypeOf,NativeIteratorPrototype=getProto&&getProto(getProto(values([])));NativeIteratorPrototype&&NativeIteratorPrototype!==Op&&hasOwn.call(NativeIteratorPrototype,iteratorSymbol)&&(IteratorPrototype=NativeIteratorPrototype);var Gp=GeneratorFunctionPrototype.prototype=Generator.prototype=Object.create(IteratorPrototype);GeneratorFunction.prototype=Gp.constructor=GeneratorFunctionPrototype,GeneratorFunctionPrototype.constructor=GeneratorFunction,GeneratorFunctionPrototype[toStringTagSymbol]=GeneratorFunction.displayName="GeneratorFunction",runtime.isGeneratorFunction=function(genFun){var ctor="function"==typeof genFun&&genFun.constructor;return!!ctor&&(ctor===GeneratorFunction||"GeneratorFunction"===(ctor.displayName||ctor.name))},runtime.mark=function(genFun){return Object.setPrototypeOf?Object.setPrototypeOf(genFun,GeneratorFunctionPrototype):(genFun.__proto__=GeneratorFunctionPrototype,toStringTagSymbol in genFun||(genFun[toStringTagSymbol]="GeneratorFunction")),genFun.prototype=Object.create(Gp),genFun},runtime.awrap=function(arg){return{__await:arg}},defineIteratorMethods(AsyncIterator.prototype),AsyncIterator.prototype[asyncIteratorSymbol]=function(){return this},runtime.AsyncIterator=AsyncIterator,runtime.async=function(innerFn,outerFn,self,tryLocsList){var iter=new AsyncIterator(wrap(innerFn,outerFn,self,tryLocsList));return runtime.isGeneratorFunction(outerFn)?iter:iter.next().then(function(result){return result.done?result.value:iter.next()})},defineIteratorMethods(Gp),Gp[toStringTagSymbol]="Generator",Gp[iteratorSymbol]=function(){return this},Gp.toString=function(){return"[object Generator]"},runtime.keys=function(object){var keys=[];for(var key in object)keys.push(key);return keys.reverse(),function next(){for(;keys.length;){var key=keys.pop();if(key in object)return next.value=key,next.done=!1,next}return next.done=!0,next}},runtime.values=values,Context.prototype={constructor:Context,reset:function(skipTempReset){if(this.prev=0,this.next=0,this.sent=this._sent=undefined,this.done=!1,this.delegate=null,this.method="next",this.arg=undefined,this.tryEntries.forEach(resetTryEntry),!skipTempReset)for(var name in this)"t"===name.charAt(0)&&hasOwn.call(this,name)&&!isNaN(+name.slice(1))&&(this[name]=undefined)},stop:function(){this.done=!0;var rootRecord=this.tryEntries[0].completion;if("throw"===rootRecord.type)throw rootRecord.arg;return this.rval},dispatchException:function(exception){if(this.done)throw exception;var context=this;function handle(loc,caught){return record.type="throw",record.arg=exception,context.next=loc,caught&&(context.method="next",context.arg=undefined),!!caught}for(var i=this.tryEntries.length-1;i>=0;--i){var entry=this.tryEntries[i],record=entry.completion;if("root"===entry.tryLoc)return handle("end");if(entry.tryLoc<=this.prev){var hasCatch=hasOwn.call(entry,"catchLoc"),hasFinally=hasOwn.call(entry,"finallyLoc");if(hasCatch&&hasFinally){if(this.prev<entry.catchLoc)return handle(entry.catchLoc,!0);if(this.prev<entry.finallyLoc)return handle(entry.finallyLoc)}else if(hasCatch){if(this.prev<entry.catchLoc)return handle(entry.catchLoc,!0)}else{if(!hasFinally)throw new Error("try statement without catch or finally");if(this.prev<entry.finallyLoc)return handle(entry.finallyLoc)}}}},abrupt:function(type,arg){for(var i=this.tryEntries.length-1;i>=0;--i){var entry=this.tryEntries[i];if(entry.tryLoc<=this.prev&&hasOwn.call(entry,"finallyLoc")&&this.prev<entry.finallyLoc){var finallyEntry=entry;break}}finallyEntry&&("break"===type||"continue"===type)&&finallyEntry.tryLoc<=arg&&arg<=finallyEntry.finallyLoc&&(finallyEntry=null);var record=finallyEntry?finallyEntry.completion:{};return record.type=type,record.arg=arg,finallyEntry?(this.method="next",this.next=finallyEntry.finallyLoc,ContinueSentinel):this.complete(record)},complete:function(record,afterLoc){if("throw"===record.type)throw record.arg;return"break"===record.type||"continue"===record.type?this.next=record.arg:"return"===record.type?(this.rval=this.arg=record.arg,this.method="return",this.next="end"):"normal"===record.type&&afterLoc&&(this.next=afterLoc),ContinueSentinel},finish:function(finallyLoc){for(var i=this.tryEntries.length-1;i>=0;--i){var entry=this.tryEntries[i];if(entry.finallyLoc===finallyLoc)return this.complete(entry.completion,entry.afterLoc),resetTryEntry(entry),ContinueSentinel}},catch:function(tryLoc){for(var i=this.tryEntries.length-1;i>=0;--i){var entry=this.tryEntries[i];if(entry.tryLoc===tryLoc){var record=entry.completion;if("throw"===record.type){var thrown=record.arg;resetTryEntry(entry)}return thrown}}throw new Error("illegal catch attempt")},delegateYield:function(iterable,resultName,nextLoc){return this.delegate={iterator:values(iterable),resultName:resultName,nextLoc:nextLoc},"next"===this.method&&(this.arg=undefined),ContinueSentinel}}}function wrap(innerFn,outerFn,self,tryLocsList){var protoGenerator=outerFn&&outerFn.prototype instanceof Generator?outerFn:Generator,generator=Object.create(protoGenerator.prototype),context=new Context(tryLocsList||[]);return generator._invoke=function(innerFn,self,context){var state=GenStateSuspendedStart;return function(method,arg){if(state===GenStateExecuting)throw new Error("Generator is already running");if(state===GenStateCompleted){if("throw"===method)throw arg;return doneResult()}for(context.method=method,context.arg=arg;;){var delegate=context.delegate;if(delegate){var delegateResult=maybeInvokeDelegate(delegate,context);if(delegateResult){if(delegateResult===ContinueSentinel)continue;return delegateResult}}if("next"===context.method)context.sent=context._sent=context.arg;else if("throw"===context.method){if(state===GenStateSuspendedStart)throw state=GenStateCompleted,context.arg;context.dispatchException(context.arg)}else"return"===context.method&&context.abrupt("return",context.arg);state=GenStateExecuting;var record=tryCatch(innerFn,self,context);if("normal"===record.type){if(state=context.done?GenStateCompleted:GenStateSuspendedYield,record.arg===ContinueSentinel)continue;return{value:record.arg,done:context.done}}"throw"===record.type&&(state=GenStateCompleted,context.method="throw",context.arg=record.arg)}}}(innerFn,self,context),generator}function tryCatch(fn,obj,arg){try{return{type:"normal",arg:fn.call(obj,arg)}}catch(err){return{type:"throw",arg:err}}}function Generator(){}function GeneratorFunction(){}function GeneratorFunctionPrototype(){}function defineIteratorMethods(prototype){["next","throw","return"].forEach(function(method){prototype[method]=function(arg){return this._invoke(method,arg)}})}function AsyncIterator(generator){function invoke(method,arg,resolve,reject){var record=tryCatch(generator[method],generator,arg);if("throw"!==record.type){var result=record.arg,value=result.value;return value&&"object"==typeof value&&hasOwn.call(value,"__await")?Promise.resolve(value.__await).then(function(value){invoke("next",value,resolve,reject)},function(err){invoke("throw",err,resolve,reject)}):Promise.resolve(value).then(function(unwrapped){result.value=unwrapped,resolve(result)},reject)}reject(record.arg)}var previousPromise;this._invoke=function(method,arg){function callInvokeWithMethodAndArg(){return new Promise(function(resolve,reject){invoke(method,arg,resolve,reject)})}return previousPromise=previousPromise?previousPromise.then(callInvokeWithMethodAndArg,callInvokeWithMethodAndArg):callInvokeWithMethodAndArg()}}function maybeInvokeDelegate(delegate,context){var method=delegate.iterator[context.method];if(method===undefined){if(context.delegate=null,"throw"===context.method){if(delegate.iterator.return&&(context.method="return",context.arg=undefined,maybeInvokeDelegate(delegate,context),"throw"===context.method))return ContinueSentinel;context.method="throw",context.arg=new TypeError("The iterator does not provide a 'throw' method")}return ContinueSentinel}var record=tryCatch(method,delegate.iterator,context.arg);if("throw"===record.type)return context.method="throw",context.arg=record.arg,context.delegate=null,ContinueSentinel;var info=record.arg;return info?info.done?(context[delegate.resultName]=info.value,context.next=delegate.nextLoc,"return"!==context.method&&(context.method="next",context.arg=undefined),context.delegate=null,ContinueSentinel):info:(context.method="throw",context.arg=new TypeError("iterator result is not an object"),context.delegate=null,ContinueSentinel)}function pushTryEntry(locs){var entry={tryLoc:locs[0]};1 in locs&&(entry.catchLoc=locs[1]),2 in locs&&(entry.finallyLoc=locs[2],entry.afterLoc=locs[3]),this.tryEntries.push(entry)}function resetTryEntry(entry){var record=entry.completion||{};record.type="normal",delete record.arg,entry.completion=record}function Context(tryLocsList){this.tryEntries=[{tryLoc:"root"}],tryLocsList.forEach(pushTryEntry,this),this.reset(!0)}function values(iterable){if(iterable){var iteratorMethod=iterable[iteratorSymbol];if(iteratorMethod)return iteratorMethod.call(iterable);if("function"==typeof iterable.next)return iterable;if(!isNaN(iterable.length)){var i=-1,next=function next(){for(;++i<iterable.length;)if(hasOwn.call(iterable,i))return next.value=iterable[i],next.done=!1,next;return next.value=undefined,next.done=!0,next};return next.next=next}}return{next:doneResult}}function doneResult(){return{value:undefined,done:!0}}}(function(){return this}()||Function("return this")());"use strict";
var global = {};
var _get = function get(object, property, receiver) { if (object === null) object = Function.prototype; var desc = Object.getOwnPropertyDescriptor(object, property); if (desc === undefined) { var parent = Object.getPrototypeOf(object); if (parent === null) { return undefined; } else { return get(parent, property, receiver); } } else if ("value" in desc) { return desc.value; } else { var getter = desc.get; if (getter === undefined) { return undefined; } return getter.call(receiver); } };

var _slicedToArray = function () { function sliceIterator(arr, i) { var _arr = []; var _n = true; var _d = false; var _e = undefined; try { for (var _i = arr[Symbol.iterator](), _s; !(_n = (_s = _i.next()).done); _n = true) { _arr.push(_s.value); if (i && _arr.length === i) break; } } catch (err) { _d = true; _e = err; } finally { try { if (!_n && _i["return"]) _i["return"](); } finally { if (_d) throw _e; } } return _arr; } return function (arr, i) { if (Array.isArray(arr)) { return arr; } else if (Symbol.iterator in Object(arr)) { return sliceIterator(arr, i); } else { throw new TypeError("Invalid attempt to destructure non-iterable instance"); } }; }();

var _createClass = function () { function defineProperties(target, props) { for (var i = 0; i < props.length; i++) { var descriptor = props[i]; descriptor.enumerable = descriptor.enumerable || false; descriptor.configurable = true; if ("value" in descriptor) descriptor.writable = true; Object.defineProperty(target, descriptor.key, descriptor); } } return function (Constructor, protoProps, staticProps) { if (protoProps) defineProperties(Constructor.prototype, protoProps); if (staticProps) defineProperties(Constructor, staticProps); return Constructor; }; }();

var _typeof2 = typeof Symbol === "function" && typeof Symbol.iterator === "symbol" ? function (obj) { return typeof obj; } : function (obj) { return obj && typeof Symbol === "function" && obj.constructor === Symbol && obj !== Symbol.prototype ? "symbol" : typeof obj; };

function _toConsumableArray(arr) { if (Array.isArray(arr)) { for (var i = 0, arr2 = Array(arr.length); i < arr.length; i++) { arr2[i] = arr[i]; } return arr2; } else { return Array.from(arr); } }

function _possibleConstructorReturn(self, call) { if (!self) { throw new ReferenceError("this hasn't been initialised - super() hasn't been called"); } return call && (typeof call === "object" || typeof call === "function") ? call : self; }

function _inherits(subClass, superClass) { if (typeof superClass !== "function" && superClass !== null) { throw new TypeError("Super expression must either be null or a function, not " + typeof superClass); } subClass.prototype = Object.create(superClass && superClass.prototype, { constructor: { value: subClass, enumerable: false, writable: true, configurable: true } }); if (superClass) Object.setPrototypeOf ? Object.setPrototypeOf(subClass, superClass) : subClass.__proto__ = superClass; }

function _classCallCheck(instance, Constructor) { if (!(instance instanceof Constructor)) { throw new TypeError("Cannot call a class as a function"); } }

(function (f) {
  if ((typeof exports === "undefined" ? "undefined" : _typeof2(exports)) === "object" && typeof module !== "undefined") {
    module.exports = f();
  } else if (typeof define === "function" && define.amd) {
    define([], f);
  } else {
    var g;if (typeof window !== "undefined") {
      g = window;
    } else if (typeof global !== "undefined") {
      g = global;
    } else if (typeof self !== "undefined") {
      g = self;
    } else {
      g = this;
    }g.runtime = f();
  }
})(function () {
  var define, module, exports;return function e(t, n, r) {
    function s(o, u) {
      if (!n[o]) {
        if (!t[o]) {
          var a = typeof require == "function" && require;if (!u && a) return a(o, !0);if (i) return i(o, !0);var f = new Error("Cannot find module '" + o + "'");throw f.code = "MODULE_NOT_FOUND", f;
        }var l = n[o] = { exports: {} };t[o][0].call(l.exports, function (e) {
          var n = t[o][1][e];return s(n ? n : e);
        }, l, l.exports, e, t, n, r);
      }return n[o].exports;
    }var i = typeof require == "function" && require;for (var o = 0; o < r.length; o++) {
      s(r[o]);
    }return s;
  }({ 1: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug"),
          Loom_1 = require("./src/Loom");function start(e) {
        rug.log("Loom started");var t = {};return e && (t = JSON.parse(e)), new Loom_1.default(t);
      }exports.start = start;
    }, { "./src/Loom": 79, "textile-rug": 57 }], 2: [function (require, module, exports) {
      "use strict";
      var nop = function nop() {};function makeUnaryDerivatives(a) {
        return void 0 === a ? { scalar: nop, tensor: nop } : { scalar: new Function("_x", ["var x = _x.x;", "var out = this.x;", "_x.dx += (" + a + ") * this.dx;"].join("\n")), tensor: new Function("_x", ["var n = _x.x.length;", "while (n--) {", "\tvar x = _x.x.data[n];", "\tvar out = this.x.data[n];", "   _x.dx.data[n] += (" + a + ") * this.dx.data[n];", "}"].join("\n")) };
      }function makeBinaryDerivatives(a, t) {
        return void 0 === a && void 0 === t ? { scalar: [nop, nop], tensor: [nop, nop] } : { scalar: [new Function("_x", "_y", ["var x = _x.x;", 'var y = (typeof _y === "number") ? _y : _y.x;', "var out = this.x;", "_x.dx += (" + a + ") * this.dx;"].join("\n")), new Function("_x", "_y", ['var x = (typeof _x === "number") ? _x : _x.x;', "var y = _y.x;", "var out = this.x;", "_y.dx += (" + t + ") * this.dx;"].join("\n"))], tensor: [new Function("_x", "_y", ["var _xx = _x.x;", "var _yx = _y.x || _y;", "var n = _xx.length;", 'if (typeof _yx === "number") {', "\twhile (n--) {", "\t\tvar x = _xx.data[n];", "\t\tvar y = _yx;", "\t\tvar out = this.x.data[n];", "\t   _x.dx.data[n] += (" + a + ") * this.dx.data[n];", "\t}", "} else {", "\twhile (n--) {", "\t\tvar x = _xx.data[n];", "\t\tvar y = _yx.data[n];", "\t\tvar out = this.x.data[n];", "\t   _x.dx.data[n] += (" + a + ") * this.dx.data[n];", "\t}", "}"].join("\n")), new Function("_x", "_y", ["var _xx = _x.x || _x;", "var _yx = _y.x;", "var n = _xx.length;", 'if (typeof _yx === "number") {', "\twhile (n--) {", "\t\tvar x = _xx.data[n];", "\t\tvar y = _yx;", "\t\tvar out = this.x.data[n];", "\t   _y.dx += (" + t + ") * this.dx.data[n];", "\t}", "} else {", "\twhile (n--) {", "\t\tvar x = _xx.data[n];", "\t\tvar y = _yx.data[n];", "\t\tvar out = this.x.data[n];", "\t   _y.dx.data[n] += (" + t + ") * this.dx.data[n];", "\t}", "}"].join("\n"))] };
      }var d = {};d.neg = makeUnaryDerivatives("-1"), d.add = makeBinaryDerivatives("1", "1"), d.sub = makeBinaryDerivatives("1", "-1"), d.mul = makeBinaryDerivatives("y", "x"), d.div = makeBinaryDerivatives("1/y", "-x/(y*y)"), d.sqrt = makeUnaryDerivatives("1/(2*out)"), d.exp = makeUnaryDerivatives("out"), d.log = makeUnaryDerivatives("1/x"), d.pow = makeBinaryDerivatives("y*Math.pow(x,y-1)", "Math.log(x)*out"), d.sin = makeUnaryDerivatives("Math.cos(x)"), d.cos = makeUnaryDerivatives("-Math.sin(x)"), d.tan = makeUnaryDerivatives("1 + out*out"), d.asin = makeUnaryDerivatives("1 / Math.sqrt(1 - x*x)"), d.acos = makeUnaryDerivatives("-1 / Math.sqrt(1 - x*x)"), d.atan = makeUnaryDerivatives("1 / (1 + x*x)"), d.atan2 = makeBinaryDerivatives("y/(x*x + y*y)", "-x/(x*x + y*y)"), d.sinh = makeUnaryDerivatives("Math.cosh(x)"), d.cosh = makeUnaryDerivatives("Math.sinh(x)"), d.tanh = makeUnaryDerivatives("1 - out*out"), d.asinh = makeUnaryDerivatives("1 / Math.sqrt(x*x + 1)"), d.acosh = makeUnaryDerivatives("1 / Math.sqrt(x*x - 1)"), d.atanh = makeUnaryDerivatives("1 / (1 - x*x)"), d.sigmoid = makeUnaryDerivatives("out * (1 - out)"), d.abs = makeUnaryDerivatives("x >= 0 ? 1 : -1"), d.floor = makeUnaryDerivatives(), d.ceil = makeUnaryDerivatives(), d.round = makeUnaryDerivatives(), d.min = makeBinaryDerivatives(), d.max = makeBinaryDerivatives(), module.exports = d;
    }, {}], 3: [function (require, module, exports) {
      "use strict";
      var assert = require("assert"),
          graph = require("./graph.js"),
          Node = graph.Node,
          Tensor = require("../tensor.js");function checkOutputType(n) {
        assert(n === Tensor || n === Number, "Attempting to create AD function with invalid output type '" + n + "'; valid options are 'Number' and 'Tensor'");
      }function newUnaryFunction(n) {
        var t = n.OutputType,
            r = n.name,
            e = n.forward,
            i = n.backward;checkOutputType(t);var a = t === Tensor ? graph.TensorNode : graph.ScalarNode;function u() {
          i.call(this, this.inputs[0]);
        }return function (n) {
          if (n instanceof Node) {
            var t = [n];return new a(e(n.x), t, t, u, r);
          }return e(n);
        };
      }function newBinaryFunction(n) {
        var t = n.OutputType,
            r = n.name,
            e = n.forward,
            i = n.backward1,
            a = n.backward2;checkOutputType(t);var u = t === Tensor ? graph.TensorNode : graph.ScalarNode;function o() {
          i.call(this, this.inputs[0], this.inputs[1].x), a.call(this, this.inputs[0].x, this.inputs[1]);
        }function c() {
          i.call(this, this.inputs[0], this.inputs[1]);
        }function s() {
          a.call(this, this.inputs[0], this.inputs[1]);
        }return function (n, t) {
          var i = n instanceof Node,
              a = t instanceof Node;if (i && a) {
            var p = [n, t];return new u(e(n.x, t.x), p, p, o, r);
          }return i ? new u(e(n.x, t), [n], [n, t], c, r) : a ? new u(e(n, t.x), [t], [n, t], s, r) : e(n, t);
        };
      }function newFunction(n) {
        var t = n.OutputType,
            r = n.name,
            e = n.forward,
            i = n.backward,
            a = n.getParents;checkOutputType(t);var u = t === Tensor ? graph.TensorNode : graph.ScalarNode;function o() {
          i.apply(this, this.inputs);
        }return function () {
          for (var n = e.apply(null, arguments), t = a.apply(null, arguments), i = new Array(arguments.length), c = 0; c < i.length; ++c) {
            i[c] = arguments[c];
          }return 0 === t.length ? n : new u(n, t, i, o, r);
        };
      }function naryGetParents() {
        for (var n = 1 === arguments.length && arguments[0] instanceof Array ? arguments[0] : arguments, t = [], r = n.length; r--;) {
          var e = n[r];e instanceof Node && t.push(e);
        }return t;
      }function liftUnaryFunction(n) {
        return function (t) {
          return n(t instanceof Node ? t.x : t);
        };
      }function liftBinaryFunction(n) {
        return function (t, r) {
          var e = t instanceof Node ? t.x : t,
              i = r instanceof Node ? r.x : r;return n(e, i);
        };
      }module.exports = { newUnaryFunction: newUnaryFunction, newBinaryFunction: newBinaryFunction, newFunction: newFunction, naryGetParents: naryGetParents, liftUnaryFunction: liftUnaryFunction, liftBinaryFunction: liftBinaryFunction };
    }, { "../tensor.js": 18, "./graph.js": 5, "assert": 20 }], 4: [function (require, module, exports) {
      "use strict";
      var Tensor = require("../tensor.js"),
          graph = require("./graph.js"),
          Node = graph.Node,
          func = require("./func.js"),
          derivs = require("./derivatives.js"),
          Scalar = Number;Math.sigmoid = function (n) {
        return 1 / (1 + Math.exp(-n));
      };function makeFunctions(n) {
        var r = {};function t(r) {
          return n === Tensor ? r.tensor : r.scalar;
        }var a = n === Scalar ? "scalar." : "tensor.",
            e = { neg: n === Tensor ? function (n) {
            return n.neg();
          } : function (n) {
            return -n;
          } };for (var o in e) {
          r[o] = func.newUnaryFunction({ OutputType: n, name: a + o, forward: e[o], backward: t(derivs[o]) });
        }var u = { add: n === Tensor ? function (n, r) {
            return n.add(r);
          } : function (n, r) {
            return n + r;
          }, sub: n === Tensor ? function (n, r) {
            return n.sub(r);
          } : function (n, r) {
            return n - r;
          }, mul: n === Tensor ? function (n, r) {
            return n.mul(r);
          } : function (n, r) {
            return n * r;
          }, div: n === Tensor ? function (n, r) {
            return n.div(r);
          } : function (n, r) {
            return n / r;
          } };for (var o in u) {
          r[o] = func.newBinaryFunction({ OutputType: n, name: a + o, forward: u[o], backward1: t(derivs[o])[0], backward2: t(derivs[o])[1] });
        }for (var s = ["floor", "ceil", "round", "sqrt", "exp", "log", "abs", "sin", "cos", "tan", "asin", "acos", "atan", "sinh", "cosh", "tanh", "asinh", "acosh", "atanh", "sigmoid"], i = ["pow", "min", "max", "atan2"], f = 0; f < s.length; f++) {
          var c = s[f],
              d = n === Tensor ? new Function("x", "return x." + c + "();") : new Function("x", "return Math." + c + "(x);");r[c] = func.newUnaryFunction({ OutputType: n, name: a + c, forward: d, backward: t(derivs[c]) });
        }for (f = 0; f < i.length; f++) {
          c = i[f], d = n === Tensor ? new Function("x", "y", "return x." + c + "(y);") : new Function("x", "y", "return Math." + c + "(x, y);");r[c] = func.newBinaryFunction({ OutputType: n, name: a + c, forward: d, backward1: t(derivs[c])[0], backward2: t(derivs[c])[1] });
        }return r.isNaN = n === Scalar ? func.liftUnaryFunction(isNaN) : func.liftUnaryFunction(function (n) {
          return n.isNaN();
        }), r.isFinite = n === Scalar ? func.liftUnaryFunction(isFinite) : func.liftUnaryFunction(function (n) {
          return n.isFinite();
        }), r;
      }var fns = { scalar: makeFunctions(Scalar), tensor: makeFunctions(Tensor) };Object.getOwnPropertyNames(Math).forEach(function (n) {
        fns.scalar.hasOwnProperty(n) || (fns.scalar[n] = Math[n]);
      }), fns.scalar.eq = func.liftBinaryFunction(function (n, r) {
        return n == r;
      }), fns.scalar.neq = func.liftBinaryFunction(function (n, r) {
        return n != r;
      }), fns.scalar.peq = func.liftBinaryFunction(function (n, r) {
        return n === r;
      }), fns.scalar.pneq = func.liftBinaryFunction(function (n, r) {
        return n !== r;
      }), fns.scalar.gt = func.liftBinaryFunction(function (n, r) {
        return n > r;
      }), fns.scalar.lt = func.liftBinaryFunction(function (n, r) {
        return n < r;
      }), fns.scalar.geq = func.liftBinaryFunction(function (n, r) {
        return n >= r;
      }), fns.scalar.leq = func.liftBinaryFunction(function (n, r) {
        return n <= r;
      }), fns.tensor.transpose = func.newUnaryFunction({ OutputType: Tensor, name: "transpose", forward: function forward(n) {
          return n.transpose();
        }, backward: function backward(n) {
          for (var r = this.x.dims[0], t = this.x.dims[1], a = 0; a < r; a++) {
            for (var e = 0; e < t; e++) {
              n.dx.data[e * r + a] += this.dx.data[a * t + e];
            }
          }
        } }), fns.tensor.diagonal = func.newUnaryFunction({ OutputType: Tensor, name: "diagonal", forward: function forward(n) {
          return n.diagonal();
        }, backward: function backward(n) {
          for (var r = n.dx.dims[0], t = 0; t < r; t++) {
            n.dx.data[t] += this.dx.data[t * (r + 1)];
          }
        } }), fns.tensor.inverse = func.newUnaryFunction({ OutputType: Tensor, name: "inverse", forward: function forward(n) {
          return n.inverse();
        }, backward: function backward(n) {
          var r = this.x.transpose();n.dx = n.dx.add(r.dot(this.dx).dot(r).neg());
        } }), fns.tensor.determinant = func.newUnaryFunction({ OutputType: Number, name: "determinant", forward: function forward(n) {
          return n.determinant();
        }, backward: function backward(n) {
          for (var r = n.x.dims[0], t = n.x.inverse(), a = 0; a < r; a++) {
            for (var e = 0; e < r; e++) {
              n.dx.data[a * r + e] += this.x * this.dx * t.data[e * r + a];
            }
          }
        } }), fns.tensor.dot = func.newBinaryFunction({ OutputType: Tensor, name: "dot", forward: function forward(n, r) {
          return n.dot(r);
        }, backward1: function backward1(n, r) {
          for (var t = ad.value(n), a = ad.value(r), e = t.dims[0], o = t.dims[1], u = a.dims[1], s = u, i = 0; i < e; i++) {
            for (var f = 0; f < o; f++) {
              for (var c = 0, d = 0; d < s; d++) {
                c += this.dx.data[i * s + d] * a.data[f * u + d];
              }n.dx.data[i * o + f] += c;
            }
          }
        }, backward2: function backward2(n, r) {
          for (var t = ad.value(n), a = ad.value(r), e = t.dims[0], o = t.dims[1], u = a.dims[0], s = a.dims[1], i = s, f = 0; f < u; f++) {
            for (var c = 0; c < s; c++) {
              for (var d = 0, l = 0; l < e; l++) {
                d += this.dx.data[l * i + c] * t.data[l * o + f];
              }r.dx.data[f * s + c] += d;
            }
          }
        } }), fns.tensor.cholesky = func.newUnaryFunction({ OutputType: Tensor, name: "cholesky", forward: function forward(n) {
          return n.cholesky();
        }, backward: function backward(n) {
          var r,
              t,
              a,
              e = this.dx.tril(),
              o = this.x.dims[0];for (a = o - 1; a >= 0; a--) {
            for (t = a + 1; t < o; t++) {
              for (r = t; r < o; r++) {
                e.data[r * o + a] -= e.data[r * o + t] * this.x.data[t * o + a], e.data[t * o + a] -= e.data[r * o + t] * this.x.data[r * o + a];
              }
            }for (t = a + 1; t < o; t++) {
              e.data[t * o + a] /= this.x.data[a * o + a], e.data[a * o + a] -= e.data[t * o + a] * this.x.data[t * o + a];
            }e.data[a * o + a] /= 2 * this.x.data[a * o + a];
          }n.dx.addeq(e);
        } }), fns.tensor.sumreduce = func.newUnaryFunction({ OutputType: Scalar, name: "sumreduce", forward: function forward(n) {
          return n.sumreduce();
        }, backward: function backward(n) {
          for (var r = n.dx.data.length; r--;) {
            n.dx.data[r] += this.dx;
          }
        } }), fns.tensor.allreduce = func.liftUnaryFunction(function (n) {
        return n.allreduce();
      }), fns.tensor.anyreduce = func.liftUnaryFunction(function (n) {
        return n.anyreduce();
      }), fns.tensor.get = func.newFunction({ OutputType: Scalar, name: "tensor.get", forward: function forward(n, r) {
          return n instanceof Node ? n.x.data[r] : n.data[r];
        }, backward: function backward(n, r) {
          n instanceof Node && (n.dx.data[r] += this.dx);
        }, getParents: function getParents(n, r) {
          return n instanceof Node ? [n] : [];
        } }), fns.tensor.toScalars = function (n) {
        for (var r = n instanceof Node ? n.x.length : n.length, t = new Array(r); r--;) {
          t[r] = fns.tensor.get(n, r);
        }return t;
      }, fns.tensor.range = func.newFunction({ OutputType: Tensor, name: "tensor.range", forward: function forward(n, r, t) {
          n = n instanceof Node ? n.x : n;for (var a = t - r, e = new Tensor([a]); a--;) {
            var o = r + a;e.data[a] = n.data[o];
          }return e;
        }, backward: function backward(n, r, t) {
          if (n instanceof Node) for (var a = t - r; a--;) {
            var e = r + a;n.dx.data[e] += this.dx.data[a];
          }
        }, getParents: function getParents(n, r, t) {
          return n instanceof Node ? [n] : [];
        } }), fns.tensor.split = function (n, r) {
        for (var t = new Array(r.length), a = 0, e = 0; e < r.length; e++) {
          var o = r[e];t[e] = fns.tensor.range(n, a, a + o), a += o;
        }return t;
      }, fns.tensor.fromScalars = func.newFunction({ OutputType: Tensor, name: "tensor.fromScalars", forward: function forward() {
          for (var n = 1 === arguments.length && arguments[0] instanceof Array ? arguments[0] : arguments, r = n.length, t = new Tensor([r]); r--;) {
            var a = n[r];t.data[r] = a instanceof Node ? a.x : a;
          }return t;
        }, backward: function backward() {
          for (var n = 1 === arguments.length && arguments[0] instanceof Array ? arguments[0] : arguments, r = n.length; r--;) {
            var t = n[r];t instanceof Node && (t.dx += this.dx.data[r]);
          }
        }, getParents: func.naryGetParents }), fns.tensor.concat = func.newFunction({ OutputType: Tensor, name: "tensor.concat", forward: function forward() {
          for (var n = 1 === arguments.length && arguments[0] instanceof Array ? arguments[0] : arguments, r = n.length, t = 0; r--;) {
            t += (s = (u = n[r]) instanceof Node ? u.x : u).length;
          }var a = new Tensor([t]);r = n.length;for (var e = 0, o = 0; o < r; o++) {
            var u,
                s = (u = n[o]) instanceof Node ? u.x : u;a.copy(s, e), e += s.length;
          }return a;
        }, backward: function backward() {
          for (var n = 1 === arguments.length && arguments[0] instanceof Array ? arguments[0] : arguments, r = n.length, t = 0, a = 0; a < r; a++) {
            var e = n[a];if (e instanceof Node) {
              for (var o = e, u = o.dx.length; u--;) {
                o.dx.data[u] += this.dx.data[t + u];
              }t += o.dx.length;
            } else t += e.length;
          }
        }, getParents: func.naryGetParents }), fns.tensor.reshape = function (n, r) {
        if (n instanceof Node) {
          var t = n.refClone();return t.x.reshape(r), t.dx.reshape(r), t;
        }var a = n.refClone();return a.reshape(r), a;
      }, fns.scalar.sum = func.newFunction({ OutputType: Scalar, name: "scalar.sum", forward: function forward() {
          for (var n = 1 === arguments.length && arguments[0] instanceof Array ? arguments[0] : arguments, r = 0, t = n.length; t--;) {
            var a = n[t];r += a instanceof Node ? a.x : a;
          }return r;
        }, backward: function backward() {
          for (var n = 1 === arguments.length && arguments[0] instanceof Array ? arguments[0] : arguments, r = n.length; r--;) {
            var t = n[r];t instanceof Node && (t.dx += this.dx);
          }
        }, getParents: func.naryGetParents }), fns.tensor.softmax = func.newUnaryFunction({ OutputType: Tensor, name: "tensor.softmax", forward: function forward(n) {
          return n.softmax();
        }, backward: function backward(n) {
          for (var r = n.dx.data.length, t = 0, a = 0; a < r; a++) {
            t += this.x.data[a] * this.dx.data[a];
          }for (var e = 0; e < r; e++) {
            n.dx.data[e] += this.x.data[e] * (this.dx.data[e] - t);
          }
        } }), module.exports = fns;
    }, { "../tensor.js": 18, "./derivatives.js": 2, "./func.js": 3, "./graph.js": 5 }], 5: [function (require, module, exports) {
      "use strict";
      var Tensor = require("../tensor.js");function Node(e, o, t, r, p) {
        this.x = e, this.parents = o, this.inputs = t, void 0 !== r && (this.backward = r), this.outDegree = 0, this.name = p || "node";
      }Node.prototype.copy = function (e) {
        this.x = e.x, this.parents = e.parents, this.inputs = e.inputs, void 0 !== e.backward && (this.backward = e.backward), this.outDegree = e.outDegree, this.name = e.name;
      }, Node.prototype.clone = function () {
        var e = Object.create(Node.prototype);return e.copy(this), e;
      }, Node.prototype.computeOutDegree = function () {
        for (var e = [this]; e.length > 0;) {
          var o = e.pop();if (o.outDegree++, 1 === o.outDegree) for (var t = o.parents.length; t--;) {
            e.push(o.parents[t]);
          }
        }
      }, Node.prototype.backpropRec = function () {
        for (var e = [this]; e.length > 0;) {
          var o = e.pop();if (o.outDegree--, 0 === o.outDegree) {
            o.backward();for (var t = o.parents.length; t--;) {
              e.push(o.parents[t]);
            }
          }
        }
      }, Node.prototype.zeroDerivativesRec = function () {
        for (var e = [this]; e.length > 0;) {
          var o = e.pop();if (o.outDegree--, 0 === o.outDegree) {
            o.zeroDerivativesImpl();for (var t = o.parents.length; t--;) {
              e.push(o.parents[t]);
            }
          }
        }
      }, Node.prototype.zeroDerivatives = function () {
        this.computeOutDegree(), this.zeroDerivativesRec();
      }, Node.prototype.backward = function () {};function ScalarNode(e, o, t, r, p) {
        Node.call(this, e, o, t, r, p || "scalarNode"), this.dx = 0;
      }ScalarNode.prototype = Object.create(Node.prototype), ScalarNode.prototype.copy = function (e) {
        Node.prototype.copy.call(this, e), this.dx = e.dx;
      }, ScalarNode.prototype.clone = function () {
        var e = Object.create(ScalarNode.prototype);return e.copy(this), e;
      }, ScalarNode.prototype.backprop = function () {
        this.dx = 1, this.computeOutDegree(), this.backpropRec();
      }, ScalarNode.prototype.zeroDerivativesImpl = function () {
        this.dx = 0;
      };function TensorNode(e, o, t, r, p) {
        Node.call(this, e, o, t, r, p || "tensorNode"), this.dx = new Tensor(e.dims);
      }TensorNode.prototype = Object.create(Node.prototype), TensorNode.prototype.copy = function (e) {
        Node.prototype.copy.call(this, e), this.x = e.x.clone(), this.dx = e.dx.clone();
      }, TensorNode.prototype.clone = function () {
        var e = Object.create(Tensor.prototype);return e.copy(this), e;
      }, TensorNode.prototype.refCopy = function (e) {
        Node.prototype.copy.call(this, e), this.x = e.x.refClone(), this.dx = e.dx.refClone();
      }, TensorNode.prototype.refClone = function () {
        var e = Object.create(TensorNode.prototype);return e.refCopy(this), e;
      }, TensorNode.prototype.backprop = function () {
        this.dx.fill(1), this.computeOutDegree(), this.backpropRec();
      }, TensorNode.prototype.zeroDerivativesImpl = function () {
        this.dx.zero();
      }, module.exports = { Node: Node, ScalarNode: ScalarNode, TensorNode: TensorNode };
    }, { "../tensor.js": 18 }], 6: [function (require, module, exports) {
      "use strict";
      var utils = require("../utils.js"),
          graph = require("./graph.js"),
          Tensor = require("../tensor.js"),
          Node = graph.Node,
          ScalarNode = graph.ScalarNode,
          TensorNode = graph.TensorNode,
          emptylist = [];function liftScalar(e, n) {
        return new ScalarNode(e, emptylist, emptylist, void 0, n);
      }function liftTensor(e, n) {
        return new TensorNode(e, emptylist, emptylist, void 0, n);
      }function doLift(e, n) {
        return e instanceof Tensor ? liftTensor(e, n) : liftScalar(e, n);
      }var ad = { lift: function lift(e, n) {
          return e instanceof Node ? e : doLift(e, n);
        }, isLifted: function isLifted(e) {
          return e instanceof Node;
        }, value: function value(e) {
          return e instanceof Node ? e.x : e;
        }, derivative: function derivative(e) {
          return e.dx;
        } };ad.params = function (e, n) {
        return ad.lift(new Tensor(e).fillRandom(), n);
      };var func = require("./func.js"),
          functions = require("./functions.js");ad = utils.mergeObjects(ad, func, functions), module.exports = ad;
    }, { "../tensor.js": 18, "../utils.js": 19, "./func.js": 3, "./functions.js": 4, "./graph.js": 5 }], 7: [function (require, module, exports) {
      "use strict";
      var assert = require("assert"),
          utils = require("../utils.js"),
          Network = require("./network.js");function compound(e, t, r) {
        function n(e) {
          Network.call(this), this.name = r || "compoundNetwork", this.networks = e.slice();for (var t = 0; t < e.length; t++) {
            this.paramGetters = this.paramGetters.concat(e[t].paramGetters), this.paramSetters = this.paramSetters.concat(e[t].paramSetters);
          }this.paramGetters = utils.deduplicate(this.paramGetters), this.paramSetters = utils.deduplicate(this.paramSetters);
        }return (n.prototype = Object.create(Network.prototype)).eval = e, n.prototype.setTraining = function (e) {
          Network.prototype.setTraining.call(this, e);for (var t = 0; t < this.networks.length; t++) {
            this.networks[t].setTraining(e);
          }
        }, r ? (n.prototype.serializeJSON = function () {
          return { type: r, networks: this.networks.map(function (e) {
              return e.serializeJSON();
            }) };
        }, Network.deserializers[r] = function (e) {
          return new n(e.networks.map(function (e) {
            return Network.deserializeJSON(e);
          }));
        }) : n.prototype.serializeJSON = function () {
          assert(!1, "Cannot serialize unnamed compound network.");
        }, new n(t);
      }function ASTNode(e, t) {
        this.type = e, this.parents = t || [];
      }function SelectNetwork(e) {
        Network.call(this), this.name = "select", this.i = e;
      }SelectNetwork.prototype = Object.create(Network.prototype), SelectNetwork.prototype.eval = function (e) {
        return e[this.i];
      }, SelectNetwork.prototype.serializeJSON = function () {
        return { type: "select", i: this.i };
      }, Network.deserializers.select = function (e) {
        return new SelectNetwork(e.i);
      }, ASTNode.prototype.split = function (e) {
        for (var t = new Array(e), r = 0; r < e; r++) {
          var n = new SelectNetwork(r);t[r] = n.compose(this);
        }return t;
      };function input() {
        return new ASTNode("input");
      }Network.prototype.compose = function () {
        var e = new ASTNode("compose", Array.prototype.slice.call(arguments));return e.network = this, e;
      };function compile(e, t, r, n) {
        for (var o = 0; o < e.length; o++) {
          assert("input" === e[o].type, "Inputs to composite neural network must be nn.ast.input()");
        }var i = [];for (o = 0; o < t.length; o++) {
          for (var s = [t[o]]; s.length > 0;) {
            if ("input" !== (p = s.pop()).type && -1 === i.indexOf(p)) {
              i.push(p);for (o = 0; o < p.parents.length; o++) {
                s.push(p.parents[o]);
              }
            }
          }
        }i.reverse();var a = "var args = arguments;\n",
            u = [];for (o = 0; o < i.length; o++) {
          var p,
              c = (p = i[o]).parents.map(function (t) {
            var r = e.indexOf(t);return -1 !== r ? "args[" + r + "]" : -1 !== (r = i.indexOf(t)) ? "r" + r : void assert(!1, "impossible");
          });if (a += "var r" + o + " = this.networks[" + o + "].eval(" + c + ");\n", n) {
            var l = "r" + o,
                m = l + "_val";a += ["var " + m + " = " + l + ".x || " + l + ";", "if (!" + m + ".isFinite().allreduce()) {", '\tvar err = "Non-finite value in output of network ' + o + ' ("+' + ("this.networks[" + o + "]") + '.name+")\\n";', '   err += "Output:\\n";', '\terr += "["+' + m + '.toString()+"]\\n";', '   err += "Inputs:\\n";', c.map(function (e) {
              return '\terr += "["+' + ("(" + e + ".x || " + e + ")") + '.toString()+"]\\n";';
            }).join("\n"), "   throw new Error(err);", "}"].join("\n");
          }-1 !== t.indexOf(p) && u.push("r" + o);
        }a += "return " + (u.length > 1 ? "[" + u + "]" : u[0]) + ";";var f = compound(new Function(a), i.map(function (e) {
          return e.network;
        }));return f.name = r || "compiledNetwork", f.nodes = e.concat(i), f.inputs = e.map(function (e) {
          return f.nodes.indexOf(e);
        }), f.outputs = t.map(function (e) {
          return f.nodes.indexOf(e);
        }), f.serializeJSON = function () {
          var e = this.nodes.map(function (e) {
            var t = { type: e.type, parents: e.parents.map(function (e) {
                return this.nodes.indexOf(e);
              }.bind(this)) };return "compose" === t.type && (t.network = e.network.serializeJSON()), t;
          }.bind(this));return { type: "compiled", name: this.name, nodes: e, inputs: this.inputs, outputs: this.outputs };
        }, f;
      }Network.deserializers.compiled = function (e) {
        for (var t = [], r = 0; r < e.nodes.length; r++) {
          var n = e.nodes[r],
              o = new ASTNode(n.type, n.parents.map(function (e) {
            return t[e];
          }));"compose" === n.type && (o.network = Network.deserializeJSON(n.network)), t.push(o);
        }return compile(e.inputs.map(function (e) {
          return t[e];
        }), e.outputs.map(function (e) {
          return t[e];
        }), e.name);
      };function sequence(e, t, r) {
        for (var n = input(), o = n, i = 0; i < e.length; i++) {
          o = e[i].compose(o);
        }var s = compile([n], [o], void 0, r);return s.name = t || "sequenceNetwork", s.serializeJSON = function () {
          return { type: "sequence", name: this.name, networks: this.networks.map(function (e) {
              return e.serializeJSON();
            }) };
        }, s;
      }Network.deserializers.sequence = function (e) {
        return sequence(e.networks.map(function (e) {
          return Network.deserializeJSON(e);
        }), e.name);
      }, module.exports = { compound: compound, ast: { input: input, compile: compile }, sequence: sequence };
    }, { "../utils.js": 19, "./network.js": 10, "assert": 20 }], 8: [function (require, module, exports) {
      "use strict";
      var utils = require("../utils.js"),
          Network = require("./network.js");module.exports = { Network: Network, deserializeJSON: Network.deserializeJSON };var lifting = require("./lifting.js"),
          composition = require("./composition.js"),
          lifted = require("./networks/lifted.js"),
          linear = require("./networks/linear.js"),
          convolution = require("./networks/convolution.js"),
          pooling = require("./networks/pooling.js"),
          activation = require("./networks/activation.js"),
          perceptron = require("./networks/perceptron.js"),
          misc = require("./networks/misc.js");module.exports = utils.mergeObjects(module.exports, lifting, composition, lifted, linear, convolution, pooling, activation, perceptron, misc);
    }, { "../utils.js": 19, "./composition.js": 7, "./lifting.js": 9, "./network.js": 10, "./networks/activation.js": 11, "./networks/convolution.js": 12, "./networks/lifted.js": 13, "./networks/linear.js": 14, "./networks/misc.js": 15, "./networks/perceptron.js": 16, "./networks/pooling.js": 17 }], 9: [function (require, module, exports) {
      "use strict";
      var Network = require("./network.js");function lift(r, e) {
        var t = new Network();return t.eval = r, t.name = e || "liftedNetwork", e ? (t.serializeJSON = function () {
          return { type: e };
        }, Network.deserializers[e] = function (r) {
          return t;
        }) : t.serializeJSON = function () {
          assert(!1, "Cannot serialize unnamed lifted network.");
        }, t;
      }function partialeval(r, e) {
        var t = function t() {
          var t = Array.prototype.slice.call(arguments),
              n = lift(function (e) {
            var n = Array.prototype.slice.call(arguments);return r.apply(null, n.concat(t));
          });return n.name = e, e && (n.serializeJSON = function () {
            for (var r = { type: e }, n = 0; n < t.length; n++) {
              r["arg" + n] = t[n];
            }return r;
          }), n;
        };return e && (Network.deserializers[e] = function (r) {
          var e = [];for (var n in r) {
            if (n.startsWith("arg")) {
              e[parseInt(n.slice(3))] = r[n];
            }
          }return t.apply(null, e);
        }), t;
      }module.exports = { lift: lift, partialeval: partialeval };
    }, { "./network.js": 10 }], 10: [function (require, module, exports) {
      "use strict";
      var assert = require("assert");function Network() {
        this.name = "", this.isTraining = !1, this.paramGetters = [], this.paramSetters = [];
      }Network.prototype.eval = function () {
        assert(!1, "Neural networks must implement the 'eval' method.");
      }, Network.prototype.getParameters = function () {
        return void 0 === this.__parameters && (this.__parameters = this.paramGetters.map(function (e) {
          return e();
        })), this.__parameters;
      }, Network.prototype.setParameters = function (e) {
        e.length !== this.paramSetters.length && assert(!1, "Network.setParameters: size mismatch (network has " + this.paramSetters.length + " parameters, not " + e.length);for (var t = 0; t < e.length; t++) {
          this.paramSetters[t](e[t]);
        }this.__parameters = e.slice();
      }, Network.prototype.setTraining = function (e) {
        this.isTraining = e;
      }, Network.prototype.serializeJSON = function () {
        assert(!1, "Neural networks must implement the 'serializeJSON' method.");
      }, Network.deserializers = {}, Network.deserializeJSON = function (e) {
        return assert(void 0 !== e.type, "Network JSON blob has no 'type' field."), assert(Network.deserializers.hasOwnProperty(e.type), "Network JSON blob has unrecognized type '" + e.type + "'"), Network.deserializers[e.type](e);
      }, module.exports = Network;
    }, { "assert": 20 }], 11: [function (require, module, exports) {
      "use strict";
      var Tensor = require("../../tensor.js"),
          ad = require("../../ad"),
          lift = require("../lifting.js").lift,
          relu = lift(ad.newUnaryFunction({ OutputType: Tensor, name: "relu", forward: function forward(e) {
          for (var r = (e = ad.value(e)).clone(), t = e.length; t--;) {
            r.data[t] = r.data[t] < 0 ? 0 : r.data[t];
          }return r;
        }, backward: function backward(e) {
          for (var r = e.x.length; r--;) {
            e.dx.data[r] += e.x.data[r] <= 0 ? 0 : this.dx.data[r];
          }
        } }), "relu"),
          sigmoidCentered = lift(function (e) {
        return ad.tensor.sub(ad.tensor.mul(ad.tensor.sigmoid(e), 2), 1);
      });module.exports = { relu: relu, sigmoidCentered: sigmoidCentered };
    }, { "../../ad": 6, "../../tensor.js": 18, "../lifting.js": 9 }], 12: [function (require, module, exports) {
      "use strict";
      var Tensor = require("../../tensor.js"),
          ad = require("../../ad"),
          Network = require("../network.js"),
          assert = require("assert");function ConvolutionNetwork(t, i, e, r, a, s, o, n, d) {
        Network.call(this), this.name = d || "convolution", this.inDepth = t, this.outDepth = i, this.filterWidth = e, this.filterHeight = r, this.strideX = a, this.strideY = s, this.padX = o, this.padY = n, this.filters = ad.params([i, t, r, e], this.name + "_filters"), this.biases = ad.params([i], this.name + "_biases"), this.paramGetters = [function () {
          return this.filters;
        }.bind(this), function () {
          return this.biases;
        }.bind(this)], this.paramSetters = [function (t) {
          this.filters = t;
        }.bind(this), function (t) {
          this.biases = t;
        }.bind(this)];
      }ConvolutionNetwork.prototype = Object.create(Network.prototype), ConvolutionNetwork.prototype.serializeJSON = function () {
        return { type: "convolution", name: this.name, inDepth: this.inDepth, outDepth: this.outDepth, filterWidth: this.filterWidth, filterHeight: this.filterHeight, strideX: this.strideX, strideY: this.strideY, padX: this.padX, padY: this.padY, filters: ad.value(this.filters).toFlatArray(), biases: ad.value(this.biases).toFlatArray() };
      }, Network.deserializers.convolution = function (t) {
        var i = new ConvolutionNetwork(t.inDepth, t.outDepth, t.filterWidth, t.filterHeight, t.strideX, t.strideY, t.padX, t.padY, t.name);return ad.value(i.filters).fromFlatArray(t.filters), ad.value(i.biases).fromFlatArray(t.biases), i;
      };var convolve = ad.newFunction({ OutputType: Tensor, name: "convolution", forward: function forward(t, i, e, r, a, s, o) {
          t = ad.value(t), i = ad.value(i), e = ad.value(e);var n = i.dims[2],
              d = i.dims[3],
              h = t.dims[0],
              l = t.dims[1],
              u = t.dims[2],
              v = i.dims[0],
              f = Math.floor((l + 2 * o - n) / a + 1),
              p = Math.floor((u + 2 * s - d) / r + 1);h !== i.dims[1] && assert(!1, "Convolutional network: input depth is " + h + " but should be " + i.dims[1]);for (var m = new Tensor([v, f, p]), c = 0; c < v; c++) {
            for (var b = -s, w = -o, k = 0; k < f; w += a, k++) {
              b = -s;for (var X = 0; X < p; b += r, X++) {
                for (var Y = e.data[c], N = 0; N < h; N++) {
                  for (var y = 0; y < n; y++) {
                    for (var D = w + y, g = 0; g < d; g++) {
                      var x = b + g;if (D >= 0 && D < l && x >= 0 && x < u) {
                        var C = x + u * (D + l * N),
                            T = g + d * (y + n * (N + h * c));Y += i.data[T] * t.data[C];
                      }
                    }
                  }
                }m.data[X + p * (k + f * c)] = Y;
              }
            }
          }return m;
        }, backward: function backward(t, i, e, r, a, s, o) {
          for (var n = ad.value(t), d = ad.value(i), h = t !== n, l = i !== d, u = e !== ad.value(e), v = d.dims[2], f = d.dims[3], p = n.dims[0], m = n.dims[1], c = n.dims[2], b = d.dims[0], w = this.x.dims[1], k = this.x.dims[2], X = 0; X < b; X++) {
            for (var Y = -s, N = -o, y = 0; y < w; N += a, y++) {
              Y = -s;for (var D = 0; D < k; Y += r, D++) {
                var g = this.dx.data[D + k * (y + w * X)];u && (e.dx.data[X] += g);for (var x = 0; x < p; x++) {
                  for (var C = 0; C < v; C++) {
                    for (var T = N + C, F = 0; F < f; F++) {
                      var H = Y + F;if (T >= 0 && T < m && H >= 0 && H < c) {
                        var W = H + c * (T + m * x),
                            q = F + f * (C + v * (x + p * X));h && (t.dx.data[W] += d.data[q] * g), l && (i.dx.data[q] += n.data[W] * g);
                      }
                    }
                  }
                }
              }
            }
          }
        }, getParents: function getParents(t, i, e, r, a, s, o) {
          var n = [];return ad.isLifted(t) && n.push(t), ad.isLifted(i) && n.push(i), ad.isLifted(e) && n.push(e), n;
        } });ConvolutionNetwork.prototype.eval = function (t) {
        var i = this.isTraining ? this.filters : ad.value(this.filters),
            e = this.isTraining ? this.biases : ad.value(this.biases);return convolve(t, i, e, this.strideX, this.strideY, this.padX, this.padY);
      };function convolution(t, i) {
        var e = t.inDepth || 1,
            r = t.outDepth || 1,
            a = t.filterWidth || t.filterSize,
            s = t.filterHeight || t.filterSize,
            o = t.strideX || t.stride || 1,
            n = t.strideY || t.stride || 1,
            d = t.padX || t.pad || "same",
            h = t.padY || t.pad || "same";return "same" === d && (d = Math.floor((a - 1) / 2)), "same" === h && (h = Math.floor((s - 1) / 2)), new ConvolutionNetwork(e, r, a, s, o, n, d, h, i);
      }module.exports = { convolution: convolution, convolve: convolve };
    }, { "../../ad": 6, "../../tensor.js": 18, "../network.js": 10, "assert": 20 }], 13: [function (require, module, exports) {
      "use strict";
      var adfunctions = require("../../ad/functions.js"),
          lifting = require("../lifting.js");module.exports = {};for (var fnname in adfunctions.tensor) {
        module.exports[fnname] = lifting.lift(adfunctions.tensor[fnname], fnname);
      }module.exports.range = lifting.partialeval(adfunctions.tensor.range, "range"), module.exports.split = lifting.partialeval(adfunctions.tensor.split, "split"), module.exports.reshape = lifting.partialeval(adfunctions.tensor.reshape, "reshape");
    }, { "../../ad/functions.js": 4, "../lifting.js": 9 }], 14: [function (require, module, exports) {
      "use strict";
      var Tensor = require("../../tensor.js"),
          ad = require("../../ad"),
          Network = require("../network.js"),
          assert = require("assert");function LinearNetwork(e, a, i) {
        Network.call(this), this.name = i || "linear", this.inSize = e, this.outSize = a, this.weights = ad.params([a, e], this.name + "_weights"), this.biases = ad.params([a], this.name + "_biases"), this.paramGetters = [function () {
          return this.weights;
        }.bind(this), function () {
          return this.biases;
        }.bind(this)], this.paramSetters = [function (e) {
          this.weights = e;
        }.bind(this), function (e) {
          this.biases = e;
        }.bind(this)];
      }LinearNetwork.prototype = Object.create(Network.prototype), LinearNetwork.prototype.serializeJSON = function () {
        return { type: "linear", name: this.name, inSize: this.inSize, outSize: this.outSize, weights: ad.value(this.weights).toFlatArray(), biases: ad.value(this.biases).toFlatArray() };
      }, Network.deserializers.linear = function (e) {
        var a = new LinearNetwork(e.inSize, e.outSize, e.name);return ad.value(a.weights).fromFlatArray(e.weights), ad.value(a.biases).fromFlatArray(e.biases), a;
      };var mvmuladd = ad.newFunction({ OutputType: Tensor, name: "mvmuladd", forward: function forward(e, a, i) {
          e = ad.value(e), a = ad.value(a), i = ad.value(i);var t = a.length,
              r = i.length;t !== e.dims[1] && assert(!1, "Linear network: input size is " + t + " but should be " + e.dims[1]);for (var s = i.clone(), n = 0; n < r; n++) {
            for (var d = n * t, o = 0; o < t; o++) {
              s.data[n] += e.data[d + o] * a.data[o];
            }
          }return s;
        }, backward: function backward(e, a, i) {
          for (var t = ad.value(e), r = ad.value(a), s = ad.value(i), n = e !== t, d = a !== r, o = i !== s, u = r.length, h = s.length, l = 0; l < h; l++) {
            var w = l * u,
                v = this.dx.data[l];o && (i.dx.data[l] += v);for (var m = 0; m < u; m++) {
              d && (a.dx.data[m] += t.data[w + m] * v), n && (e.dx.data[w + m] += r.data[m] * v);
            }
          }
        }, getParents: ad.naryGetParents });LinearNetwork.prototype.eval = function (e) {
        var a = this.isTraining ? this.weights : ad.value(this.weights),
            i = this.isTraining ? this.biases : ad.value(this.biases);return mvmuladd(a, e, i);
      };function linear(e, a, i) {
        return new LinearNetwork(e, a, i);
      }function LayerwiseLinearNetwork(e, a, i) {
        Network.call(this), this.name = i || "layerwiseLinear", this.inSize = e, this.outSize = a, this.weights = ad.params([a, e], this.name + "_weights"), this.biases = ad.params([a], this.name + "_biases"), this.paramGetters = [function () {
          return this.weights;
        }.bind(this), function () {
          return this.biases;
        }.bind(this)], this.paramSetters = [function (e) {
          this.weights = e;
        }.bind(this), function (e) {
          this.biases = e;
        }.bind(this)];
      }LayerwiseLinearNetwork.prototype = Object.create(Network.prototype), LayerwiseLinearNetwork.prototype.serializeJSON = function () {
        return { type: "layerwiseLinear", name: this.name, inSize: this.inSize, outSize: this.outSize, weights: ad.value(this.weights).toFlatArray(), biases: ad.value(this.biases).toFlatArray() };
      }, Network.deserializers.layerwiseLinear = function (e) {
        var a = new LayerwiseLinearNetwork(e.inSize, e.outSize, e.name);return ad.value(a.weights).fromFlatArray(e.weights), ad.value(a.biases).fromFlatArray(e.biases), a;
      };var layerwiseMVMulAdd = ad.newFunction({ OutputType: Tensor, name: "layerwiseMVMulAdd", forward: function forward(e, a, i) {
          e = ad.value(e), a = ad.value(a), i = ad.value(i);var t = e.dims[0];t !== a.dims[1] && assert(!1, "LayerwiseLinear Network: input depth is " + t + " but should be " + a.dims[1]);for (var r = e.dims[1], s = e.dims[2], n = a.dims[0], d = new Tensor([n, r, s]), o = 0; o < r; o++) {
            for (var u = 0; u < s; u++) {
              for (var h = 0; h < n; h++) {
                var l = u + s * (o + r * h);d.data[l] = i.data[h];for (var w = 0; w < t; w++) {
                  var v = w + h * t,
                      m = a.data[v],
                      f = u + s * (o + r * w),
                      y = e.data[f];d.data[l] += m * y;
                }
              }
            }
          }return d;
        }, backward: function backward(e, a, i) {
          for (var t = ad.value(e), r = ad.value(a), s = e !== t, n = a !== r, d = i !== ad.value(i), o = t.dims[1], u = t.dims[2], h = r.dims[0], l = r.dims[1], w = 0; w < o; w++) {
            for (var v = 0; v < u; v++) {
              for (var m = 0; m < h; m++) {
                var f = v + u * (w + o * m),
                    y = this.dx.data[f];d && (i.dx.data[m] += y);for (var b = 0; b < l; b++) {
                  var c = b + m * l,
                      p = v + u * (w + o * b);if (n) {
                    var g = t.data[p];a.dx.data[c] += g * y;
                  }if (s) {
                    var L = r.data[c];e.dx.data[p] += L * y;
                  }
                }
              }
            }
          }
        }, getParents: ad.naryGetParents });LayerwiseLinearNetwork.prototype.eval = function (e) {
        var a = this.isTraining ? this.weights : ad.value(this.weights),
            i = this.isTraining ? this.biases : ad.value(this.biases);return layerwiseMVMulAdd(e, a, i);
      };function layerwiseLinear(e, a, i) {
        return new LayerwiseLinearNetwork(e, a, i);
      }module.exports = { linear: linear, layerwiseLinear: layerwiseLinear };
    }, { "../../ad": 6, "../../tensor.js": 18, "../network.js": 10, "assert": 20 }], 15: [function (require, module, exports) {
      "use strict";
      var ad = require("../../ad"),
          Network = require("../network.js");function ConstantParamNetwork(a, t) {
        Network.call(this), this.name = t || "constantparams", this.dims = a, this.params = ad.params(a, this.name), this.paramGetters = [function () {
          return this.params;
        }.bind(this)], this.paramSetters = [function (a) {
          this.params = a;
        }.bind(this)];
      }ConstantParamNetwork.prototype = Object.create(Network.prototype), ConstantParamNetwork.prototype.eval = function () {
        return this.isTraining ? this.params : ad.value(this.params);
      }, ConstantParamNetwork.prototype.serializeJSON = function () {
        return { type: "constantparams", name: this.name, dims: this.dims, params: ad.value(this.params).toFlatArray() };
      }, Network.deserializers.constantparams = function (a) {
        var t = new ConstantParamNetwork(a.dims, a.name);return ad.value(t.params).fromFlatArray(a.params), t;
      };function constantparams(a, t) {
        return new ConstantParamNetwork(a, t);
      }module.exports = { constantparams: constantparams };
    }, { "../../ad": 6, "../network.js": 10 }], 16: [function (require, module, exports) {
      "use strict";
      var sequence = require("../composition.js").sequence,
          linear = require("./linear.js").linear;function mlp(e, r, n, i) {
        n = n || "mlp";for (var t = [], u = 0; u < r.length; u++) {
          var a = r[u];t.push(linear(e, a.nOut, n + "_layer" + u)), a.activation && t.push(a.activation), e = a.nOut;
        }return sequence(t, n || "multiLayerPerceptron", i);
      }module.exports = { mlp: mlp };
    }, { "../composition.js": 7, "./linear.js": 14 }], 17: [function (require, module, exports) {
      "use strict";
      var Tensor = require("../../tensor.js"),
          ad = require("../../ad"),
          Network = require("../network.js");function MaxPoolNetwork(t, i, r, e, o, a) {
        Network.call(this), this.filterWidth = t, this.filterHeight = i, this.strideX = r, this.strideY = e, this.padX = o, this.padY = a, this.name = "maxpool";
      }MaxPoolNetwork.prototype = Object.create(Network.prototype), MaxPoolNetwork.prototype.serializeJSON = function () {
        return { type: "maxpool", filterWidth: this.filterWidth, filterHeight: this.filterHeight, strideX: this.strideX, strideY: this.strideY, padX: this.padX, padY: this.padY };
      }, Network.deserializers.maxpool = function (t) {
        return new MaxPoolNetwork(t.filterWidth, t.filterHeight, t.strideX, t.strideY, t.padX, t.padY);
      };var maxIndices,
          maxpoolingImpl = ad.newFunction({ OutputType: Tensor, name: "maxpooling", forward: function forward(t, i, r, e, o, a, d) {
          var s = (t = ad.value(t)).dims[0],
              n = t.dims[1],
              l = t.dims[2],
              h = Math.floor((n + 2 * d - r) / o + 1),
              f = Math.floor((l + 2 * a - i) / e + 1),
              p = new Tensor([s, h, f]);maxIndices = new Int32Array(s * h * f);for (var m = 0; m < s; m++) {
            for (var u = -a, v = -d, c = 0; c < h; v += o, c++) {
              u = -a;for (var w = 0; w < f; u += e, w++) {
                for (var x = -1 / 0, X = -1, Y = 0; Y < r; Y++) {
                  for (var g = v + Y, k = 0; k < i; k++) {
                    var N = u + k;if (g >= 0 && g < n && N >= 0 && N < l) {
                      var M = N + l * (g + n * m),
                          P = t.data[M];P > x && (x = P, X = M);
                    }
                  }
                }var y = w + f * (c + h * m);p.data[y] = x, maxIndices[y] = X;
              }
            }
          }return p;
        }, backward: function backward(t, i, r, e, o, a, d) {
          for (var s = t.x.dims[0], n = (t.x.dims[1], t.x.dims[2], this.x.dims[1]), l = this.x.dims[2], h = 0; h < s; h++) {
            for (var f = 0; f < n; o, f++) {
              -a;for (var p = 0; p < l; e, p++) {
                var m = p + l * (f + n * h),
                    u = this.maxIndices[m];t.dx.data[u] += this.dx.data[m];
              }
            }
          }
        }, getParents: function getParents(t, i, r, e, o, a, d) {
          return ad.isLifted(t) ? [t] : [];
        } });function maxpooling(t, i, r, e, o, a, d) {
        var s = maxpoolingImpl(t, i, r, e, o, a, d);return ad.isLifted(s) && (s.maxIndices = maxIndices), s;
      }MaxPoolNetwork.prototype.eval = function (t) {
        return maxpooling(t, this.filterWidth, this.filterHeight, this.strideX, this.strideY, this.padX, this.padY);
      };function maxpool(t) {
        var i = t.filterWidth || t.filterSize,
            r = t.filterHeight || t.filterSize;return new MaxPoolNetwork(i, r, t.strideX || t.stride || i, t.strideY || t.stride || r, t.padX || t.pad || 0, t.padY || t.pad || 0);
      }function MinPoolNetwork(t, i, r, e, o, a) {
        Network.call(this), this.filterWidth = t, this.filterHeight = i, this.strideX = r, this.strideY = e, this.padX = o, this.padY = a, this.name = "minpool";
      }MinPoolNetwork.prototype = Object.create(Network.prototype), MinPoolNetwork.prototype.serializeJSON = function () {
        return { type: "minpool", filterWidth: this.filterWidth, filterHeight: this.filterHeight, strideX: this.strideX, strideY: this.strideY, padX: this.padX, padY: this.padY };
      }, Network.deserializers.minpool = function (t) {
        return new MinPoolNetwork(t.filterWidth, t.filterHeight, t.strideX, t.strideY, t.padX, t.padY);
      };var minIndices,
          minpoolingImpl = ad.newFunction({ OutputType: Tensor, name: "maxpooling", forward: function forward(t, i, r, e, o, a, d) {
          var s = (t = ad.value(t)).dims[0],
              n = t.dims[1],
              l = t.dims[2],
              h = Math.floor((n + 2 * d - r) / o + 1),
              f = Math.floor((l + 2 * a - i) / e + 1),
              p = new Tensor([s, h, f]);minIndices = new Int32Array(s * h * f);for (var m = 0; m < s; m++) {
            for (var u = -a, v = -d, c = 0; c < h; v += o, c++) {
              u = -a;for (var w = 0; w < f; u += e, w++) {
                for (var x = 1 / 0, X = -1, Y = 0; Y < r; Y++) {
                  for (var g = v + Y, k = 0; k < i; k++) {
                    var N = u + k;if (g >= 0 && g < n && N >= 0 && N < l) {
                      var M = N + l * (g + n * m),
                          P = t.data[M];P < x && (x = P, X = M);
                    }
                  }
                }var y = w + f * (c + h * m);p.data[y] = x, minIndices[y] = X;
              }
            }
          }return p;
        }, backward: function backward(t, i, r, e, o, a, d) {
          for (var s = t.x.dims[0], n = (t.x.dims[1], t.x.dims[2], this.x.dims[1]), l = this.x.dims[2], h = 0; h < s; h++) {
            for (var f = 0; f < n; o, f++) {
              -a;for (var p = 0; p < l; e, p++) {
                var m = p + l * (f + n * h),
                    u = this.minIndices[m];t.dx.data[u] += this.dx.data[m];
              }
            }
          }
        }, getParents: function getParents(t, i, r, e, o, a, d) {
          return ad.isLifted(t) ? [t] : [];
        } });function minpooling(t, i, r, e, o, a, d) {
        var s = minpoolingImpl(t, i, r, e, o, a, d);return ad.isLifted(s) && (s.minIndices = minIndices), s;
      }MinPoolNetwork.prototype.eval = function (t) {
        return minpooling(t, this.filterWidth, this.filterHeight, this.strideX, this.strideY, this.padX, this.padY);
      };function minpool(t) {
        var i = t.filterWidth || t.filterSize,
            r = t.filterHeight || t.filterSize;return new MinPoolNetwork(i, r, t.strideX || t.stride || i, t.strideY || t.stride || r, t.padX || t.pad || 0, t.padY || t.pad || 0);
      }function MeanPoolNetwork(t, i, r, e, o, a) {
        Network.call(this), this.filterWidth = t, this.filterHeight = i, this.strideX = r, this.strideY = e, this.padX = o, this.padY = a, this.name = "meanpool";
      }MeanPoolNetwork.prototype = Object.create(Network.prototype), MeanPoolNetwork.prototype.serializeJSON = function () {
        return { type: "meanpool", filterWidth: this.filterWidth, filterHeight: this.filterHeight, strideX: this.strideX, strideY: this.strideY, padX: this.padX, padY: this.padY };
      }, Network.deserializers.meanpool = function (t) {
        return new MeanPoolNetwork(t.filterWidth, t.filterHeight, t.strideX, t.strideY, t.padX, t.padY);
      };var meanpooling = ad.newFunction({ OutputType: Tensor, name: "meanpooling", forward: function forward(t, i, r, e, o, a, d) {
          for (var s = (t = ad.value(t)).dims[0], n = t.dims[1], l = t.dims[2], h = Math.floor((n + 2 * d - r) / o + 1), f = Math.floor((l + 2 * a - i) / e + 1), p = i * r, m = new Tensor([s, h, f]), u = 0; u < s; u++) {
            for (var v = -a, c = -d, w = 0; w < h; c += o, w++) {
              v = -a;for (var x = 0; x < f; v += e, x++) {
                for (var X = 0, Y = 0; Y < r; Y++) {
                  for (var g = c + Y, k = 0; k < i; k++) {
                    var N = v + k;if (g >= 0 && g < n && N >= 0 && N < l) {
                      var M = N + l * (g + n * u);X += t.data[M];
                    }
                  }
                }var P = x + f * (w + h * u);m.data[P] = X / p;
              }
            }
          }return m;
        }, backward: function backward(t, i, r, e, o, a, d) {
          for (var s = t.x.dims[0], n = t.x.dims[1], l = t.x.dims[2], h = this.x.dims[1], f = this.x.dims[2], p = i * r, m = 0; m < s; m++) {
            for (var u = -a, v = -d, c = 0; c < h; v += o, c++) {
              u = -a;for (var w = 0; w < f; u += e, w++) {
                for (var x = w + f * (c + h * m), X = this.dx.data[x] / p, Y = 0; Y < r; Y++) {
                  for (var g = v + Y, k = 0; k < i; k++) {
                    var N = u + k;if (g >= 0 && g < n && N >= 0 && N < l) {
                      var M = N + l * (g + n * m);t.dx.data[M] += X;
                    }
                  }
                }
              }
            }
          }
        }, getParents: function getParents(t, i, r, e, o, a, d) {
          return ad.isLifted(t) ? [t] : [];
        } });MeanPoolNetwork.prototype.eval = function (t) {
        return meanpooling(t, this.filterWidth, this.filterHeight, this.strideX, this.strideY, this.padX, this.padY);
      };function meanpool(t) {
        var i = t.filterWidth || t.filterSize,
            r = t.filterHeight || t.filterSize;return new MeanPoolNetwork(i, r, t.strideX || t.stride || i, t.strideY || t.stride || r, t.padX || t.pad || 0, t.padY || t.pad || 0);
      }module.exports = { maxpool: maxpool, minpool: minpool, meanpool: meanpool };
    }, { "../../ad": 6, "../../tensor.js": 18, "../network.js": 10 }], 18: [function (require, module, exports) {
      "use strict";
      var assert = require("assert"),
          utils = require("./utils.js");function TypedArrayBackingStore(t) {
        return { new: function _new(a) {
            return new t(a);
          }, set: function set(t, a, r) {
            t.set(a, r);
          } };
      }var ArrayBackingStore = { ArrayType: Array, new: function _new(t) {
          for (var a = new Array(t); t--;) {
            a[t] = 0;
          }return a;
        }, set: function set(t, a, r) {
          for (var n = 0; n < a.length; n++) {
            t[n + r] = a[n];
          }
        } },
          BackingStore = TypedArrayBackingStore(Float64Array);function Tensor(t) {
        this.dims = t;for (var a = 1, r = t.length; r--;) {
          a *= t[r];
        }this.length = a, this.data = BackingStore.new(a);
      }Object.defineProperties(Tensor.prototype, { rank: { get: function get() {
            return this.dims.length;
          } } }), Tensor.prototype.reshape = function (t) {
        for (var a = 1, r = t.length; r--;) {
          a *= t[r];
        }return assert(a === this.length, "Tensor reshape invalid size"), this.dims = t, this;
      }, Tensor.prototype.fill = function (t) {
        for (var a = this.length; a--;) {
          this.data[a] = t;
        }return this;
      }, Tensor.prototype.zero = function () {
        return this.fill(0);
      }, Tensor.prototype.fillRandom = function () {
        for (var t = 1 / this.length, a = this.length; a--;) {
          this.data[a] = utils.gaussianSample(0, t);
        }return this;
      }, Tensor.prototype.copy = function (t, a) {
        return a = a || 0, BackingStore.set(this.data, t.data, a), this;
      }, Tensor.prototype.clone = function () {
        return new Tensor(this.dims).copy(this);
      }, Tensor.prototype.refCopy = function (t) {
        return this.dims = t.dims, this.length = t.length, this.data = t.data, this;
      }, Tensor.prototype.refClone = function () {
        return Object.create(Tensor.prototype).refCopy(this);
      }, Tensor.prototype.get = function (t) {
        for (var a = 0, r = this.dims.length, n = 0; n < r; n++) {
          a = a * this.dims[n] + t[n];
        }return this.data[a];
      }, Tensor.prototype.set = function (t, a) {
        for (var r = 0, n = this.dims.length, o = 0; o < n; o++) {
          r = r * this.dims[o] + t[o];
        }this.data[r] = a;
      };function toArrayRec(t, a) {
        if (a.length === t.rank) return t.get(a);for (var r = a.length, n = [], o = 0; o < t.dims[r]; o++) {
          n.push(toArrayRec(t, a.concat([o])));
        }return n;
      }Tensor.prototype.toArray = function () {
        return toArrayRec(this, []);
      };function fromArrayRec(t, a, r) {
        if (r instanceof Array) for (var n = a.length, o = 0; o < t.dims[n]; o++) {
          fromArrayRec(t, a.concat([o]), r[o]);
        } else t.set(a, r);
      }Tensor.prototype.fromArray = function (t) {
        return fromArrayRec(this, [], t), this;
      }, Tensor.prototype.toString = function () {
        return this.toArray().toString();
      }, Tensor.prototype.toFlatArray = function () {
        return Array.prototype.slice.call(this.data);
      }, Tensor.prototype.fromFlatArray = function (t) {
        return BackingStore.set(this.data, t, 0), this;
      };function addUnaryMethod(t, a) {
        var r = new Function(["var n = this.data.length;", "while (n--) {", "\tvar x = this.data[n];", "\tthis.data[n] = " + a + ";", "}", "return this;"].join("\n"));Tensor.prototype[t + "eq"] = r, Tensor.prototype[t] = function () {
          var t = this.clone();return r.call(t);
        };
      }function addBinaryMethod(t, a) {
        var r = new Function("s", ["var n = this.data.length;", "var b = s;", "while (n--) {", "\tvar a = this.data[n];", "\tthis.data[n] = " + a + ";", "}", "return this;"].join("\n")),
            n = new Function("t", ["var n = this.data.length;", "while (n--) {", "\tvar a = this.data[n];", "\tvar b = t.data[n];", "\tthis.data[n] = " + a + ";", "}", "return this;"].join("\n")),
            o = function o(t) {
          return t.constructor === Tensor ? n.call(this, t) : r.call(this, t);
        };Tensor.prototype[t + "eq"] = o, Tensor.prototype[t] = function (t) {
          var a = this.clone();return o.call(a, t);
        };
      }function addReduction(t, a, r) {
        Tensor.prototype[t + "reduce"] = new Function(["var accum = " + a + ";", "var n = this.data.length;", "while (n--) {", "\tvar x = this.data[n];", "\taccum = " + r + ";", "}", "return accum;"].join("\n"));
      }addUnaryMethod("neg", "-x"), addUnaryMethod("round", "Math.round(x)"), addUnaryMethod("log", "Math.log(x)"), addUnaryMethod("exp", "Math.exp(x)"), addUnaryMethod("sqrt", "Math.sqrt(x)"), addUnaryMethod("abs", "Math.abs(x)"), addUnaryMethod("ceil", "Math.ceil(x)"), addUnaryMethod("floor", "Math.floor(x)"), addUnaryMethod("cos", "Math.cos(x)"), addUnaryMethod("sin", "Math.sin(x)"), addUnaryMethod("tan", "Math.tan(x)"), addUnaryMethod("acos", "Math.acos(x)"), addUnaryMethod("asin", "Math.asin(x)"), addUnaryMethod("atan", "Math.atan(x)"), addUnaryMethod("cosh", "Math.cosh(x)"), addUnaryMethod("sinh", "Math.sinh(x)"), addUnaryMethod("tanh", "Math.tanh(x)"), addUnaryMethod("acosh", "Math.acosh(x)"), addUnaryMethod("asinh", "Math.asinh(x)"), addUnaryMethod("atanh", "Math.atanh(x)"), addUnaryMethod("sigmoid", "1 / (1 + Math.exp(-x))"), addUnaryMethod("isFinite", "isFinite(x)"), addUnaryMethod("isNaN", "isNaN(x)"), addUnaryMethod("invert", "1/x"), addUnaryMethod("pseudoinvert", "x === 0 ? 0 : 1/x"), addBinaryMethod("add", "a + b"), addBinaryMethod("sub", "a - b"), addBinaryMethod("mul", "a * b"), addBinaryMethod("div", "a / b"), addBinaryMethod("mod", "a % b"), addBinaryMethod("min", "Math.min(a, b)"), addBinaryMethod("max", "Math.max(a, b)"), addBinaryMethod("pow", "Math.pow(a, b)"), addBinaryMethod("atan2", "Math.atan2(a, b)"), addBinaryMethod("eq", "a === b"), addBinaryMethod("neq", "a !== b"), addBinaryMethod("gt", "a > b"), addBinaryMethod("ge", "a >= b"), addBinaryMethod("lt", "a < b"), addBinaryMethod("le", "a <= b"), addReduction("sum", "0", "accum + x"), addReduction("min", "Infinity", "Math.min(accum, x)"), addReduction("max", "-Infinity", "Math.max(accum, x)"), addReduction("all", "true", "accum && (x !== 0)"), addReduction("any", "false", "accum || (x !== 0)"), Tensor.prototype.softmax = function () {
        for (var t = -1 / 0, a = this.data.length; a--;) {
          t = Math.max(t, this.data[a]);
        }var r = new Tensor(this.dims);a = this.data.length;for (var n = 0; a--;) {
          r.data[a] = Math.exp(this.data[a] - t), n += r.data[a];
        }for (a = this.data.length; a--;) {
          r.data[a] /= n;
        }return r;
      }, Tensor.prototype.transpose = function () {
        assert.ok(2 === this.rank);for (var t = this.dims[0], a = this.dims[1], r = new Tensor([a, t]), n = 0; n < t; n++) {
          for (var o = 0; o < a; o++) {
            r.data[o * t + n] = this.data[n * a + o];
          }
        }return r;
      }, Tensor.prototype.diagonal = function () {
        assert.ok(2 === this.rank), assert.ok(1 === this.dims[1]);for (var t = this.dims[0], a = new Tensor([t, t]), r = 0; r < t; r++) {
          a.data[r * (t + 1)] = this.data[r];
        }return a;
      }, Tensor.prototype.inverse = function () {
        assert.ok(2 === this.rank), assert.ok(this.dims[0] === this.dims[1]);var t,
            a,
            r,
            n,
            o,
            e,
            i,
            s,
            d = this.dims[0],
            h = [];for (o = 0; o < d; o++) {
          for (t = new Float64Array(d), h.push(t), e = 0; e < d; e++) {
            t[e] = this.data[o * d + e];
          }
        }var u = [];for (o = 0; o < d; o++) {
          for (r = new Array(d), u.push(r), e = 0; e < d; e++) {
            r[e] = o === e ? 1 : 0;
          }
        }for (e = 0; e < d; ++e) {
          var c = -1,
              y = -1;for (o = e; o !== d; ++o) {
            (i = Math.abs(h[o][e])) > y && (c = o, y = i);
          }for (a = h[c], h[c] = h[e], h[e] = a, n = u[c], u[c] = u[e], u[e] = n, s = a[e], i = e; i !== d; ++i) {
            a[i] /= s;
          }for (i = d - 1; -1 !== i; --i) {
            n[i] /= s;
          }for (o = d - 1; -1 !== o; --o) {
            if (o !== e) {
              for (t = h[o], r = u[o], s = t[e], i = e + 1; i !== d; ++i) {
                t[i] -= a[i] * s;
              }for (i = d - 1; i > 0; --i) {
                r[i] -= n[i] * s, r[--i] -= n[i] * s;
              }0 === i && (r[0] -= n[0] * s);
            }
          }
        }return new Tensor([d, d]).fromArray(u);
      }, Tensor.prototype.determinant = function () {
        assert.ok(2 === this.rank), assert.ok(this.dims[0] === this.dims[1]);var t,
            a,
            r,
            n,
            o,
            e,
            i,
            s,
            d = this.dims[0],
            h = 1,
            u = [];for (t = 0; t < d; t++) {
          for (o = new Float64Array(d), u.push(o), a = 0; a < d; a++) {
            o[a] = this.data[t * d + a];
          }
        }for (a = 0; a < d - 1; a++) {
          for (r = a, t = a + 1; t < d; t++) {
            Math.abs(u[t][a]) > Math.abs(u[r][a]) && (r = t);
          }for (r !== a && (i = u[r], u[r] = u[a], u[a] = i, h *= -1), n = u[a], t = a + 1; t < d; t++) {
            for (e = (o = u[t])[a] / n[a], r = a + 1; r < d - 1; r += 2) {
              s = r + 1, o[r] -= n[r] * e, o[s] -= n[s] * e;
            }r !== d && (o[r] -= n[r] * e);
          }if (0 === n[a]) return 0;h *= n[a];
        }return h * u[a][a];
      }, Tensor.prototype.dot = function (t) {
        var a = t;if (2 !== this.rank || 2 !== a.rank) throw new Error("Inputs to dot should have rank = 2.");if (this.dims[1] !== a.dims[0]) throw new Error("Dimension mismatch in dot. Inputs have dimension " + this.dims + " and " + a.dims + ".");for (var r = this.dims[1], n = this.dims[0], o = a.dims[1], e = new Tensor([n, o]), i = 0; i < n; i++) {
          for (var s = 0; s < o; s++) {
            for (var d = 0, h = 0; h < r; h++) {
              d += this.data[i * r + h] * a.data[o * h + s];
            }e.data[i * o + s] = d;
          }
        }return e;
      }, Tensor.prototype.cholesky = function () {
        assert.ok(2 === this.rank && this.dims[0] === this.dims[1], "cholesky is only defined for square matrices.");for (var t, a = this.dims[0], r = new Tensor([a, a]), n = 0; n < a; n++) {
          for (var o = 0; o <= n; o++) {
            t = 0;for (var e = 0; e < o; e++) {
              t += r.data[n * a + e] * r.data[o * a + e];
            }r.data[n * a + o] = n === o ? Math.sqrt(this.data[n * a + n] - t) : 1 / r.data[o * a + o] * (this.data[n * a + o] - t);
          }
        }return r;
      }, Tensor.prototype.tril = function () {
        assert.ok(2 === this.rank && this.dims[0] === this.dims[1], "tril is only defined for square matrices.");for (var t = this.dims[0], a = new Tensor([t, t]), r = 0; r < t; r++) {
          for (var n = 0; n <= r; n++) {
            a.data[r * t + n] = this.data[r * t + n];
          }
        }return a;
      }, module.exports = Tensor;
    }, { "./utils.js": 19, "assert": 20 }], 19: [function (require, module, exports) {
      "use strict";
      function gaussianSample(e, t) {
        var r, a, n, u, c;do {
          r = 1 - Math.random(), a = 1.7156 * (Math.random() - .5), c = (n = r - .449871) * n + (u = Math.abs(a) + .386595) * (.196 * u - .25472 * n);
        } while (c >= .27597 && (c > .27846 || a * a > -4 * r * r * Math.log(r)));return e + t * a / r;
      }function deduplicate(e) {
        for (var t = [], r = 0; r < e.length; r++) {
          var a = e[r];-1 === t.indexOf(a) && t.push(a);
        }return t;
      }function mergeObjects(e) {
        e = e || {};for (var t = 1; t < arguments.length; t++) {
          var r = arguments[t];for (var a in r) {
            e[a] = r[a];
          }
        }return e;
      }function cloneObject(e) {
        return mergeObjects({}, e);
      }function mergeDefaults(e, t) {
        return mergeObjects({}, t, e);
      }module.exports = { gaussianSample: gaussianSample, deduplicate: deduplicate, mergeObjects: mergeObjects, cloneObject: cloneObject, mergeDefaults: mergeDefaults };
    }, {}], 20: [function (require, module, exports) {
      (function (global) {
        "use strict";
        function compare(e, t) {
          if (e === t) return 0;for (var r = e.length, n = t.length, i = 0, a = Math.min(r, n); i < a; ++i) {
            if (e[i] !== t[i]) {
              r = e[i], n = t[i];break;
            }
          }return r < n ? -1 : n < r ? 1 : 0;
        }function isBuffer(e) {
          return global.Buffer && "function" == typeof global.Buffer.isBuffer ? global.Buffer.isBuffer(e) : !(null == e || !e._isBuffer);
        }var util = require("util/"),
            hasOwn = Object.prototype.hasOwnProperty,
            pSlice = Array.prototype.slice,
            functionsHaveNames = "foo" === function () {}.name;function pToString(e) {
          return Object.prototype.toString.call(e);
        }function isView(e) {
          return !isBuffer(e) && "function" == typeof global.ArrayBuffer && ("function" == typeof ArrayBuffer.isView ? ArrayBuffer.isView(e) : !!e && (e instanceof DataView || !!(e.buffer && e.buffer instanceof ArrayBuffer)));
        }var assert = module.exports = ok,
            regex = /\s*function\s+([^\(\s]*)\s*/;function getName(e) {
          if (util.isFunction(e)) {
            if (functionsHaveNames) return e.name;var t = e.toString().match(regex);return t && t[1];
          }
        }assert.AssertionError = function (e) {
          this.name = "AssertionError", this.actual = e.actual, this.expected = e.expected, this.operator = e.operator, e.message ? (this.message = e.message, this.generatedMessage = !1) : (this.message = getMessage(this), this.generatedMessage = !0);var t = e.stackStartFunction || fail;if (Error.captureStackTrace) Error.captureStackTrace(this, t);else {
            var r = new Error();if (r.stack) {
              var n = r.stack,
                  i = getName(t),
                  a = n.indexOf("\n" + i);if (a >= 0) {
                var s = n.indexOf("\n", a + 1);n = n.substring(s + 1);
              }this.stack = n;
            }
          }
        }, util.inherits(assert.AssertionError, Error);function truncate(e, t) {
          return "string" == typeof e ? e.length < t ? e : e.slice(0, t) : e;
        }function inspect(e) {
          if (functionsHaveNames || !util.isFunction(e)) return util.inspect(e);var t = getName(e);return "[Function" + (t ? ": " + t : "") + "]";
        }function getMessage(e) {
          return truncate(inspect(e.actual), 128) + " " + e.operator + " " + truncate(inspect(e.expected), 128);
        }function fail(e, t, r, n, i) {
          throw new assert.AssertionError({ message: r, actual: e, expected: t, operator: n, stackStartFunction: i });
        }assert.fail = fail;function ok(e, t) {
          e || fail(e, !0, t, "==", assert.ok);
        }assert.ok = ok, assert.equal = function (e, t, r) {
          e != t && fail(e, t, r, "==", assert.equal);
        }, assert.notEqual = function (e, t, r) {
          e == t && fail(e, t, r, "!=", assert.notEqual);
        }, assert.deepEqual = function (e, t, r) {
          _deepEqual(e, t, !1) || fail(e, t, r, "deepEqual", assert.deepEqual);
        }, assert.deepStrictEqual = function (e, t, r) {
          _deepEqual(e, t, !0) || fail(e, t, r, "deepStrictEqual", assert.deepStrictEqual);
        };function _deepEqual(e, t, r, n) {
          if (e === t) return !0;if (isBuffer(e) && isBuffer(t)) return 0 === compare(e, t);if (util.isDate(e) && util.isDate(t)) return e.getTime() === t.getTime();if (util.isRegExp(e) && util.isRegExp(t)) return e.source === t.source && e.global === t.global && e.multiline === t.multiline && e.lastIndex === t.lastIndex && e.ignoreCase === t.ignoreCase;if (null !== e && "object" == (typeof e === "undefined" ? "undefined" : _typeof2(e)) || null !== t && "object" == (typeof t === "undefined" ? "undefined" : _typeof2(t))) {
            if (isView(e) && isView(t) && pToString(e) === pToString(t) && !(e instanceof Float32Array || e instanceof Float64Array)) return 0 === compare(new Uint8Array(e.buffer), new Uint8Array(t.buffer));if (isBuffer(e) !== isBuffer(t)) return !1;var i = (n = n || { actual: [], expected: [] }).actual.indexOf(e);return -1 !== i && i === n.expected.indexOf(t) || (n.actual.push(e), n.expected.push(t), objEquiv(e, t, r, n));
          }return r ? e === t : e == t;
        }function isArguments(e) {
          return "[object Arguments]" == Object.prototype.toString.call(e);
        }function objEquiv(e, t, r, n) {
          if (null === e || void 0 === e || null === t || void 0 === t) return !1;if (util.isPrimitive(e) || util.isPrimitive(t)) return e === t;if (r && Object.getPrototypeOf(e) !== Object.getPrototypeOf(t)) return !1;var i = isArguments(e),
              a = isArguments(t);if (i && !a || !i && a) return !1;if (i) return _deepEqual(e = pSlice.call(e), t = pSlice.call(t), r);var s,
              o,
              u = objectKeys(e),
              f = objectKeys(t);if (u.length !== f.length) return !1;for (u.sort(), f.sort(), o = u.length - 1; o >= 0; o--) {
            if (u[o] !== f[o]) return !1;
          }for (o = u.length - 1; o >= 0; o--) {
            if (!_deepEqual(e[s = u[o]], t[s], r, n)) return !1;
          }return !0;
        }assert.notDeepEqual = function (e, t, r) {
          _deepEqual(e, t, !1) && fail(e, t, r, "notDeepEqual", assert.notDeepEqual);
        }, assert.notDeepStrictEqual = notDeepStrictEqual;function notDeepStrictEqual(e, t, r) {
          _deepEqual(e, t, !0) && fail(e, t, r, "notDeepStrictEqual", notDeepStrictEqual);
        }assert.strictEqual = function (e, t, r) {
          e !== t && fail(e, t, r, "===", assert.strictEqual);
        }, assert.notStrictEqual = function (e, t, r) {
          e === t && fail(e, t, r, "!==", assert.notStrictEqual);
        };function expectedException(e, t) {
          if (!e || !t) return !1;if ("[object RegExp]" == Object.prototype.toString.call(t)) return t.test(e);try {
            if (e instanceof t) return !0;
          } catch (e) {}return !Error.isPrototypeOf(t) && !0 === t.call({}, e);
        }function _tryBlock(e) {
          var t;try {
            e();
          } catch (e) {
            t = e;
          }return t;
        }function _throws(e, t, r, n) {
          var i;if ("function" != typeof t) throw new TypeError('"block" argument must be a function');"string" == typeof r && (n = r, r = null), i = _tryBlock(t), n = (r && r.name ? " (" + r.name + ")." : ".") + (n ? " " + n : "."), e && !i && fail(i, r, "Missing expected exception" + n);var a = "string" == typeof n,
              s = !e && util.isError(i),
              o = !e && i && !r;if ((s && a && expectedException(i, r) || o) && fail(i, r, "Got unwanted exception" + n), e && i && r && !expectedException(i, r) || !e && i) throw i;
        }assert.throws = function (e, t, r) {
          _throws(!0, e, t, r);
        }, assert.doesNotThrow = function (e, t, r) {
          _throws(!1, e, t, r);
        }, assert.ifError = function (e) {
          if (e) throw e;
        };var objectKeys = Object.keys || function (e) {
          var t = [];for (var r in e) {
            hasOwn.call(e, r) && t.push(r);
          }return t;
        };
      }).call(this, typeof global !== "undefined" ? global : typeof self !== "undefined" ? self : typeof window !== "undefined" ? window : {});
    }, { "util/": 70 }], 21: [function (require, module, exports) {
      !function (t, e) {
        "use strict";
        function i() {}i.TO_RAD = Math.PI / 180, i.TO_DEG = 180 / Math.PI, i.PI_X2 = 2 * Math.PI, i.PI_DIV4 = Math.PI / 4;var a = Object.create(i.prototype, { version: { value: "2.0.23" }, radius: { value: 6378137 }, minLat: { value: -90 }, maxLat: { value: 90 }, minLon: { value: -180 }, maxLon: { value: 180 }, sexagesimalPattern: { value: /^([0-9]{1,3})°\s*([0-9]{1,3}(?:\.(?:[0-9]{1,2}))?)'\s*(([0-9]{1,3}(\.([0-9]{1,4}))?)"\s*)?([NEOSW]?)$/ }, measures: { value: Object.create(Object.prototype, { m: { value: 1 }, km: { value: .001 }, cm: { value: 100 }, mm: { value: 1e3 }, mi: { value: 1 / 1609.344 }, sm: { value: 1 / 1852.216 }, ft: { value: 100 / 30.48 }, in: { value: 100 / 2.54 }, yd: { value: 1 / .9144 } }) }, prototype: { value: i.prototype }, extend: { value: function value(t, e) {
              for (var i in t) {
                void 0 !== a.prototype[i] && !0 !== e || ("function" == typeof t[i] && "function" == typeof t[i].bind ? a.prototype[i] = t[i].bind(a) : a.prototype[i] = t[i]);
              }
            } } });void 0 === Number.prototype.toRad && (Number.prototype.toRad = function () {
          return this * i.TO_RAD;
        }), void 0 === Number.prototype.toDeg && (Number.prototype.toDeg = function () {
          return this * i.TO_DEG;
        }), a.extend({ decimal: {}, sexagesimal: {}, distance: null, getKeys: function getKeys(t) {
            if ("[object Array]" == Object.prototype.toString.call(t)) return { longitude: t.length >= 1 ? 0 : void 0, latitude: t.length >= 2 ? 1 : void 0, elevation: t.length >= 3 ? 2 : void 0 };var e = function e(_e) {
              var i;return _e.every(function (e) {
                return "object" != (typeof t === "undefined" ? "undefined" : _typeof2(t)) || !t.hasOwnProperty(e) || (i = e, !1);
              }), i;
            },
                i = e(["lng", "lon", "longitude"]),
                a = e(["lat", "latitude"]),
                n = e(["alt", "altitude", "elevation", "elev"]);return void 0 !== a || void 0 !== i || void 0 !== n ? { latitude: a, longitude: i, elevation: n } : void 0;
          }, getLat: function getLat(t, e) {
            return !0 === e ? t[this.getKeys(t).latitude] : this.useDecimal(t[this.getKeys(t).latitude]);
          }, latitude: function latitude(t) {
            return this.getLat.call(this, t);
          }, getLon: function getLon(t, e) {
            return !0 === e ? t[this.getKeys(t).longitude] : this.useDecimal(t[this.getKeys(t).longitude]);
          }, longitude: function longitude(t) {
            return this.getLon.call(this, t);
          }, getElev: function getElev(t) {
            return t[this.getKeys(t).elevation];
          }, elevation: function elevation(t) {
            return this.getElev.call(this, t);
          }, coords: function coords(t, e) {
            var i = { latitude: !0 === e ? t[this.getKeys(t).latitude] : this.useDecimal(t[this.getKeys(t).latitude]), longitude: !0 === e ? t[this.getKeys(t).longitude] : this.useDecimal(t[this.getKeys(t).longitude]) },
                a = t[this.getKeys(t).elevation];return void 0 !== a && (i.elevation = a), i;
          }, ll: function ll(t, e) {
            return this.coords.call(this, t, e);
          }, validate: function validate(t) {
            var e = this.getKeys(t);if (void 0 === e || void 0 === e.latitude || "undefined" === e.longitude) return !1;var i = t[e.latitude],
                a = t[e.longitude];return !(void 0 === i || !this.isDecimal(i) && !this.isSexagesimal(i)) && !(void 0 === a || !this.isDecimal(a) && !this.isSexagesimal(a)) && (i = this.useDecimal(i), a = this.useDecimal(a), !(i < this.minLat || i > this.maxLat || a < this.minLon || a > this.maxLon));
          }, getDistance: function getDistance(t, e, i, n) {
            i = Math.floor(i) || 1, n = Math.floor(n) || 0;var o,
                s,
                r,
                u,
                h,
                l,
                d,
                c = this.coords(t),
                g = this.coords(e),
                m = 6356752.314245,
                f = 1 / 298.257223563,
                v = (g.longitude - c.longitude).toRad(),
                M = Math.atan((1 - f) * Math.tan(parseFloat(c.latitude).toRad())),
                p = Math.atan((1 - f) * Math.tan(parseFloat(g.latitude).toRad())),
                x = Math.sin(M),
                D = Math.cos(M),
                b = Math.sin(p),
                y = Math.cos(p),
                L = v,
                R = 100;do {
              var P = Math.sin(L),
                  N = Math.cos(L);if (0 === (l = Math.sqrt(y * P * (y * P) + (D * b - x * y * N) * (D * b - x * y * N)))) return a.distance = 0;o = x * b + D * y * N, s = Math.atan2(l, o), h = o - 2 * x * b / (u = 1 - (r = D * y * P / l) * r), isNaN(h) && (h = 0);var E = f / 16 * u * (4 + f * (4 - 3 * u));d = L, L = v + (1 - E) * f * r * (s + E * l * (h + E * o * (2 * h * h - 1)));
            } while (Math.abs(L - d) > 1e-12 && --R > 0);if (0 === R) return NaN;var I = 272331606109.84375 * u / (m * m),
                S = I / 1024 * (256 + I * (I * (74 - 47 * I) - 128)),
                F = m * (1 + I / 16384 * (4096 + I * (I * (320 - 175 * I) - 768))) * (s - S * l * (h + S / 4 * (o * (2 * h * h - 1) - S / 6 * h * (4 * l * l - 3) * (4 * h * h - 3))));if (F = F.toFixed(n), void 0 !== this.elevation(t) && void 0 !== this.elevation(e)) {
              var k = Math.abs(this.elevation(t) - this.elevation(e));F = Math.sqrt(F * F + k * k);
            }return this.distance = Math.round(F * Math.pow(10, n) / i) * i / Math.pow(10, n);
          }, getDistanceSimple: function getDistanceSimple(t, e, i) {
            i = Math.floor(i) || 1;var n = Math.round(Math.acos(Math.sin(this.latitude(e).toRad()) * Math.sin(this.latitude(t).toRad()) + Math.cos(this.latitude(e).toRad()) * Math.cos(this.latitude(t).toRad()) * Math.cos(this.longitude(t).toRad() - this.longitude(e).toRad())) * this.radius);return a.distance = Math.floor(Math.round(n / i) * i);
          }, getCenter: function getCenter(t) {
            var e = t;if ("object" == (typeof t === "undefined" ? "undefined" : _typeof2(t)) && !(t instanceof Array)) {
              e = [];for (var a in t) {
                e.push(this.coords(t[a]));
              }
            }if (!e.length) return !1;var n,
                o,
                s,
                r = 0,
                u = 0,
                h = 0;e.forEach(function (t) {
              n = this.latitude(t).toRad(), o = this.longitude(t).toRad(), r += Math.cos(n) * Math.cos(o), u += Math.cos(n) * Math.sin(o), h += Math.sin(n);
            }, this);var l = e.length;return r /= l, u /= l, h /= l, o = Math.atan2(u, r), s = Math.sqrt(r * r + u * u), { latitude: ((n = Math.atan2(h, s)) * i.TO_DEG).toFixed(6), longitude: (o * i.TO_DEG).toFixed(6) };
          }, getBounds: function getBounds(t) {
            if (!t.length) return !1;var e = this.elevation(t[0]),
                i = { maxLat: -1 / 0, minLat: 1 / 0, maxLng: -1 / 0, minLng: 1 / 0 };void 0 !== e && (i.maxElev = 0, i.minElev = 1 / 0);for (var a = 0, n = t.length; a < n; ++a) {
              i.maxLat = Math.max(this.latitude(t[a]), i.maxLat), i.minLat = Math.min(this.latitude(t[a]), i.minLat), i.maxLng = Math.max(this.longitude(t[a]), i.maxLng), i.minLng = Math.min(this.longitude(t[a]), i.minLng), e && (i.maxElev = Math.max(this.elevation(t[a]), i.maxElev), i.minElev = Math.min(this.elevation(t[a]), i.minElev));
            }return i;
          }, getCenterOfBounds: function getCenterOfBounds(t) {
            var e = this.getBounds(t),
                i = e.minLat + (e.maxLat - e.minLat) / 2,
                a = e.minLng + (e.maxLng - e.minLng) / 2;return { latitude: parseFloat(i.toFixed(6)), longitude: parseFloat(a.toFixed(6)) };
          }, getBoundsOfDistance: function getBoundsOfDistance(t, e) {
            var a,
                n,
                o = this.latitude(t),
                s = this.longitude(t),
                r = o.toRad(),
                u = s.toRad(),
                h = e / this.radius,
                l = r - h,
                d = r + h,
                c = this.maxLat.toRad(),
                g = this.minLat.toRad(),
                m = this.maxLon.toRad(),
                f = this.minLon.toRad();if (l > g && d < c) {
              var v = Math.asin(Math.sin(h) / Math.cos(r));(a = u - v) < f && (a += i.PI_X2), (n = u + v) > m && (n -= i.PI_X2);
            } else l = Math.max(l, g), d = Math.min(d, c), a = f, n = m;return [{ latitude: l.toDeg(), longitude: a.toDeg() }, { latitude: d.toDeg(), longitude: n.toDeg() }];
          }, isPointInside: function isPointInside(t, e) {
            for (var i = !1, a = -1, n = e.length, o = n - 1; ++a < n; o = a) {
              (this.longitude(e[a]) <= this.longitude(t) && this.longitude(t) < this.longitude(e[o]) || this.longitude(e[o]) <= this.longitude(t) && this.longitude(t) < this.longitude(e[a])) && this.latitude(t) < (this.latitude(e[o]) - this.latitude(e[a])) * (this.longitude(t) - this.longitude(e[a])) / (this.longitude(e[o]) - this.longitude(e[a])) + this.latitude(e[a]) && (i = !i);
            }return i;
          }, preparePolygonForIsPointInsideOptimized: function preparePolygonForIsPointInsideOptimized(t) {
            for (var e = 0, i = t.length - 1; e < t.length; e++) {
              this.longitude(t[i]) === this.longitude(t[e]) ? (t[e].constant = this.latitude(t[e]), t[e].multiple = 0) : (t[e].constant = this.latitude(t[e]) - this.longitude(t[e]) * this.latitude(t[i]) / (this.longitude(t[i]) - this.longitude(t[e])) + this.longitude(t[e]) * this.latitude(t[e]) / (this.longitude(t[i]) - this.longitude(t[e])), t[e].multiple = (this.latitude(t[i]) - this.latitude(t[e])) / (this.longitude(t[i]) - this.longitude(t[e]))), i = e;
            }
          }, isPointInsideWithPreparedPolygon: function isPointInsideWithPreparedPolygon(t, e) {
            for (var i = !1, a = this.longitude(t), n = this.latitude(t), o = 0, s = e.length - 1; o < e.length; o++) {
              (this.longitude(e[o]) < a && this.longitude(e[s]) >= a || this.longitude(e[s]) < a && this.longitude(e[o]) >= a) && (i ^= a * e[o].multiple + e[o].constant < n), s = o;
            }return i;
          }, isInside: function isInside() {
            return this.isPointInside.apply(this, arguments);
          }, isPointInCircle: function isPointInCircle(t, e, i) {
            return this.getDistance(t, e) < i;
          }, withinRadius: function withinRadius() {
            return this.isPointInCircle.apply(this, arguments);
          }, getRhumbLineBearing: function getRhumbLineBearing(t, e) {
            var a = this.longitude(e).toRad() - this.longitude(t).toRad(),
                n = Math.log(Math.tan(this.latitude(e).toRad() / 2 + i.PI_DIV4) / Math.tan(this.latitude(t).toRad() / 2 + i.PI_DIV4));return Math.abs(a) > Math.PI && (a = a > 0 ? -1 * (i.PI_X2 - a) : i.PI_X2 + a), (Math.atan2(a, n).toDeg() + 360) % 360;
          }, getBearing: function getBearing(t, e) {
            e.latitude = this.latitude(e), e.longitude = this.longitude(e), t.latitude = this.latitude(t), t.longitude = this.longitude(t);return (Math.atan2(Math.sin(e.longitude.toRad() - t.longitude.toRad()) * Math.cos(e.latitude.toRad()), Math.cos(t.latitude.toRad()) * Math.sin(e.latitude.toRad()) - Math.sin(t.latitude.toRad()) * Math.cos(e.latitude.toRad()) * Math.cos(e.longitude.toRad() - t.longitude.toRad())).toDeg() + 360) % 360;
          }, getCompassDirection: function getCompassDirection(t, e, i) {
            var a, n;switch (n = "circle" == i ? this.getBearing(t, e) : this.getRhumbLineBearing(t, e), Math.round(n / 22.5)) {case 1:
                a = { exact: "NNE", rough: "N" };break;case 2:
                a = { exact: "NE", rough: "N" };break;case 3:
                a = { exact: "ENE", rough: "E" };break;case 4:
                a = { exact: "E", rough: "E" };break;case 5:
                a = { exact: "ESE", rough: "E" };break;case 6:
                a = { exact: "SE", rough: "E" };break;case 7:
                a = { exact: "SSE", rough: "S" };break;case 8:
                a = { exact: "S", rough: "S" };break;case 9:
                a = { exact: "SSW", rough: "S" };break;case 10:
                a = { exact: "SW", rough: "S" };break;case 11:
                a = { exact: "WSW", rough: "W" };break;case 12:
                a = { exact: "W", rough: "W" };break;case 13:
                a = { exact: "WNW", rough: "W" };break;case 14:
                a = { exact: "NW", rough: "W" };break;case 15:
                a = { exact: "NNW", rough: "N" };break;default:
                a = { exact: "N", rough: "N" };}return a.bearing = n, a;
          }, getDirection: function getDirection(t, e, i) {
            return this.getCompassDirection.apply(this, arguments);
          }, orderByDistance: function orderByDistance(t, e) {
            return Object.keys(e).map(function (i) {
              var a = this.getDistance(t, e[i]),
                  n = Object.create(e[i]);return n.distance = a, n.key = i, n;
            }, this).sort(function (t, e) {
              return t.distance - e.distance;
            });
          }, isPointInLine: function isPointInLine(t, e, i) {
            return (this.getDistance(e, t, 1, 3) + this.getDistance(t, i, 1, 3)).toFixed(3) == this.getDistance(e, i, 1, 3);
          }, isPointNearLine: function isPointNearLine(t, e, i, a) {
            return this.getDistanceFromLine(t, e, i) < a;
          }, getDistanceFromLine: function getDistanceFromLine(t, e, i) {
            var a = this.getDistance(e, t, 1, 3),
                n = this.getDistance(t, i, 1, 3),
                o = this.getDistance(e, i, 1, 3),
                s = Math.acos((a * a + o * o - n * n) / (2 * a * o)),
                r = Math.acos((n * n + o * o - a * a) / (2 * n * o));return s > Math.PI / 2 ? a : r > Math.PI / 2 ? n : Math.sin(s) * a;
          }, findNearest: function findNearest(t, e, i, a) {
            i = i || 0, a = a || 1;var n = this.orderByDistance(t, e);return 1 === a ? n[i] : n.splice(i, a);
          }, getPathLength: function getPathLength(t) {
            for (var e, i = 0, a = 0, n = t.length; a < n; ++a) {
              e && (i += this.getDistance(this.coords(t[a]), e)), e = this.coords(t[a]);
            }return i;
          }, getSpeed: function getSpeed(t, e, i) {
            var n = i && i.unit || "km";"mph" == n ? n = "mi" : "kmh" == n && (n = "km");var o = a.getDistance(t, e) / (1 * e.time / 1e3 - 1 * t.time / 1e3) * 3600;return Math.round(o * this.measures[n] * 1e4) / 1e4;
          }, computeDestinationPoint: function computeDestinationPoint(t, e, i, a) {
            var n = this.latitude(t),
                o = this.longitude(t);a = void 0 === a ? this.radius : Number(a);var s = Number(e) / a,
                r = Number(i).toRad(),
                u = Number(n).toRad(),
                h = Number(o).toRad(),
                l = Math.asin(Math.sin(u) * Math.cos(s) + Math.cos(u) * Math.sin(s) * Math.cos(r)),
                d = h + Math.atan2(Math.sin(r) * Math.sin(s) * Math.cos(u), Math.cos(s) - Math.sin(u) * Math.sin(l));return d = (d + 3 * Math.PI) % (2 * Math.PI) - Math.PI, { latitude: l.toDeg(), longitude: d.toDeg() };
          }, convertUnit: function convertUnit(t, e, i) {
            if (0 === e) return 0;if (void 0 === e) {
              if (null === this.distance) throw new Error("No distance was given");if (0 === this.distance) return 0;e = this.distance;
            }if (t = t || "m", i = null == i ? 4 : i, void 0 !== this.measures[t]) return this.round(e * this.measures[t], i);throw new Error("Unknown unit for conversion.");
          }, useDecimal: function useDecimal(t) {
            if ("[object Array]" === Object.prototype.toString.call(t)) {
              var e = this;return t = t.map(function (t) {
                if (e.isDecimal(t)) return e.useDecimal(t);if ("object" == (typeof t === "undefined" ? "undefined" : _typeof2(t))) {
                  if (e.validate(t)) return e.coords(t);for (var i in t) {
                    t[i] = e.useDecimal(t[i]);
                  }return t;
                }return e.isSexagesimal(t) ? e.sexagesimal2decimal(t) : t;
              });
            }if ("object" == (typeof t === "undefined" ? "undefined" : _typeof2(t)) && this.validate(t)) return this.coords(t);if ("object" == (typeof t === "undefined" ? "undefined" : _typeof2(t))) {
              for (var i in t) {
                t[i] = this.useDecimal(t[i]);
              }return t;
            }if (this.isDecimal(t)) return parseFloat(t);if (!0 === this.isSexagesimal(t)) return parseFloat(this.sexagesimal2decimal(t));throw new Error("Unknown format.");
          }, decimal2sexagesimal: function decimal2sexagesimal(t) {
            if (t in this.sexagesimal) return this.sexagesimal[t];var e = t.toString().split("."),
                i = Math.abs(e[0]),
                a = 60 * ("0." + (e[1] || 0)),
                n = a.toString().split(".");return a = Math.floor(a), n = (60 * ("0." + (n[1] || 0))).toFixed(2), this.sexagesimal[t] = i + "° " + a + "' " + n + '"', this.sexagesimal[t];
          }, sexagesimal2decimal: function sexagesimal2decimal(t) {
            if (t in this.decimal) return this.decimal[t];var e = new RegExp(this.sexagesimalPattern).exec(t),
                i = 0,
                a = 0;e && (i = parseFloat(e[2] / 60), a = parseFloat(e[4] / 3600) || 0);var n = (parseFloat(e[1]) + i + a).toFixed(8);return n = "S" == e[7] || "W" == e[7] ? parseFloat(-n) : parseFloat(n), this.decimal[t] = n, n;
          }, isDecimal: function isDecimal(t) {
            return t = t.toString().replace(/\s*/, ""), !isNaN(parseFloat(t)) && parseFloat(t) == t;
          }, isSexagesimal: function isSexagesimal(t) {
            return t = t.toString().replace(/\s*/, ""), this.sexagesimalPattern.test(t);
          }, round: function round(t, e) {
            var i = Math.pow(10, e);return Math.round(t * i) / i;
          } }), "undefined" != typeof module && void 0 !== module.exports ? (module.exports = a, "object" == (typeof t === "undefined" ? "undefined" : _typeof2(t)) && (t.geolib = a)) : "function" == typeof define && define.amd ? define("geolib", [], function () {
          return a;
        }) : t.geolib = a;
      }(this);
    }, {}], 22: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var _typeof = "function" == typeof Symbol && "symbol" == _typeof2(Symbol.iterator) ? function (e) {
        return typeof e === "undefined" ? "undefined" : _typeof2(e);
      } : function (e) {
        return e && "function" == typeof Symbol && e.constructor === Symbol && e !== Symbol.prototype ? "symbol" : typeof e === "undefined" ? "undefined" : _typeof2(e);
      },
          asyncGenerator = function () {
        function e(e) {
          this.value = e;
        }function t(t) {
          var n, r;function i(n, r) {
            try {
              var o = t[n](r),
                  s = o.value;s instanceof e ? Promise.resolve(s.value).then(function (e) {
                i("next", e);
              }, function (e) {
                i("throw", e);
              }) : a(o.done ? "return" : "normal", o.value);
            } catch (e) {
              a("throw", e);
            }
          }function a(e, t) {
            switch (e) {case "return":
                n.resolve({ value: t, done: !0 });break;case "throw":
                n.reject(t);break;default:
                n.resolve({ value: t, done: !1 });}(n = n.next) ? i(n.key, n.arg) : r = null;
          }this._invoke = function (e, t) {
            return new Promise(function (a, o) {
              var s = { key: e, arg: t, resolve: a, reject: o, next: null };r ? r = r.next = s : (n = r = s, i(e, t));
            });
          }, "function" != typeof t.return && (this.return = void 0);
        }return "function" == typeof Symbol && Symbol.asyncIterator && (t.prototype[Symbol.asyncIterator] = function () {
          return this;
        }), t.prototype.next = function (e) {
          return this._invoke("next", e);
        }, t.prototype.throw = function (e) {
          return this._invoke("throw", e);
        }, t.prototype.return = function (e) {
          return this._invoke("return", e);
        }, { wrap: function wrap(e) {
            return function () {
              return new t(e.apply(this, arguments));
            };
          }, await: function _await(t) {
            return new e(t);
          } };
      }(),
          classCallCheck = function classCallCheck(e, t) {
        if (!(e instanceof t)) throw new TypeError("Cannot call a class as a function");
      },
          createClass = function () {
        function e(e, t) {
          for (var n = 0; n < t.length; n++) {
            var r = t[n];r.enumerable = r.enumerable || !1, r.configurable = !0, "value" in r && (r.writable = !0), Object.defineProperty(e, r.key, r);
          }
        }return function (t, n, r) {
          return n && e(t.prototype, n), r && e(t, r), t;
        };
      }(),
          defineProperty = function defineProperty(e, t, n) {
        return t in e ? Object.defineProperty(e, t, { value: n, enumerable: !0, configurable: !0, writable: !0 }) : e[t] = n, e;
      },
          inherits = function inherits(e, t) {
        if ("function" != typeof t && null !== t) throw new TypeError("Super expression must either be null or a function, not " + (typeof t === "undefined" ? "undefined" : _typeof2(t)));e.prototype = Object.create(t && t.prototype, { constructor: { value: e, enumerable: !1, writable: !0, configurable: !0 } }), t && (Object.setPrototypeOf ? Object.setPrototypeOf(e, t) : e.__proto__ = t);
      },
          possibleConstructorReturn = function possibleConstructorReturn(e, t) {
        if (!e) throw new ReferenceError("this hasn't been initialised - super() hasn't been called");return !t || "object" != (typeof t === "undefined" ? "undefined" : _typeof2(t)) && "function" != typeof t ? e : t;
      },
          slicedToArray = function () {
        return function (e, t) {
          if (Array.isArray(e)) return e;if (Symbol.iterator in Object(e)) return function (e, t) {
            var n = [],
                r = !0,
                i = !1,
                a = void 0;try {
              for (var o, s = e[Symbol.iterator](); !(r = (o = s.next()).done) && (n.push(o.value), !t || n.length !== t); r = !0) {}
            } catch (e) {
              i = !0, a = e;
            } finally {
              try {
                !r && s.return && s.return();
              } finally {
                if (i) throw a;
              }
            }return n;
          }(e, t);throw new TypeError("Invalid attempt to destructure non-iterable instance");
        };
      }(),
          toConsumableArray = function toConsumableArray(e) {
        if (Array.isArray(e)) {
          for (var t = 0, n = Array(e.length); t < e.length; t++) {
            n[t] = e[t];
          }return n;
        }return Array.from(e);
      },
          LuxonError = function (e) {
        inherits(t, e);function t() {
          return classCallCheck(this, t), possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).apply(this, arguments));
        }return t;
      }(Error),
          InvalidDateTimeError = function (e) {
        inherits(t, LuxonError);function t(e) {
          return classCallCheck(this, t), possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).call(this, "Invalid DateTime: " + e));
        }return t;
      }(),
          InvalidIntervalError = function (e) {
        inherits(t, LuxonError);function t(e) {
          return classCallCheck(this, t), possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).call(this, "Invalid Interval: " + e));
        }return t;
      }(),
          InvalidDurationError = function (e) {
        inherits(t, LuxonError);function t(e) {
          return classCallCheck(this, t), possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).call(this, "Invalid Duration: " + e));
        }return t;
      }(),
          ConflictingSpecificationError = function (e) {
        inherits(t, LuxonError);function t() {
          return classCallCheck(this, t), possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).apply(this, arguments));
        }return t;
      }(),
          InvalidUnitError = function (e) {
        inherits(t, LuxonError);function t(e) {
          return classCallCheck(this, t), possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).call(this, "Invalid unit " + e));
        }return t;
      }(),
          InvalidArgumentError = function (e) {
        inherits(t, LuxonError);function t() {
          return classCallCheck(this, t), possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).apply(this, arguments));
        }return t;
      }(),
          ZoneIsAbstractError = function (e) {
        inherits(t, LuxonError);function t() {
          return classCallCheck(this, t), possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).call(this, "Zone is an abstract class"));
        }return t;
      }(),
          Zone = function () {
        function e() {
          classCallCheck(this, e);
        }return createClass(e, [{ key: "offset", value: function value(e) {
            throw new ZoneIsAbstractError();
          } }, { key: "equals", value: function value(e) {
            throw new ZoneIsAbstractError();
          } }, { key: "type", get: function get() {
            throw new ZoneIsAbstractError();
          } }, { key: "name", get: function get() {
            throw new ZoneIsAbstractError();
          } }, { key: "universal", get: function get() {
            throw new ZoneIsAbstractError();
          } }, { key: "isValid", get: function get() {
            throw new ZoneIsAbstractError();
          } }], [{ key: "offsetName", value: function value(e, t) {
            throw new ZoneIsAbstractError();
          } }]), e;
      }(),
          singleton = null,
          LocalZone = function (e) {
        inherits(t, Zone);function t() {
          return classCallCheck(this, t), possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).apply(this, arguments));
        }return createClass(t, [{ key: "offsetName", value: function value(e, t) {
            var n = t.format,
                r = t.locale;return Util.parseZoneInfo(e, n, r);
          } }, { key: "offset", value: function value(e) {
            return -new Date(e).getTimezoneOffset();
          } }, { key: "equals", value: function value(e) {
            return "local" === e.type;
          } }, { key: "type", get: function get() {
            return "local";
          } }, { key: "name", get: function get() {
            return Util.hasIntl() ? new Intl.DateTimeFormat().resolvedOptions().timeZone : "local";
          } }, { key: "universal", get: function get() {
            return !1;
          } }, { key: "isValid", get: function get() {
            return !0;
          } }], [{ key: "instance", get: function get() {
            return null === singleton && (singleton = new t()), singleton;
          } }]), t;
      }(),
          typeToPos = { year: 0, month: 1, day: 2, hour: 3, minute: 4, second: 5 };function hackyOffset(e, t) {
        var n = e.format(t).replace(/\u200E/g, ""),
            r = /(\d+)\/(\d+)\/(\d+),? (\d+):(\d+):(\d+)/.exec(n),
            i = slicedToArray(r, 7),
            a = i[1],
            o = i[2];return [i[3], a, o, i[4], i[5], i[6]];
      }function partsOffset(e, t) {
        for (var n = e.formatToParts(t), r = [], i = 0; i < n.length; i++) {
          var a = n[i],
              o = a.type,
              s = a.value,
              u = typeToPos[o];Util.isUndefined(u) || (r[u] = parseInt(s, 10));
        }return r;
      }function isValid(e) {
        try {
          return new Intl.DateTimeFormat("en-US", { timeZone: e }).format(), !0;
        } catch (e) {
          return !1;
        }
      }var IANAZone = function (e) {
        inherits(t, Zone), createClass(t, null, [{ key: "isValidSpecier", value: function value(e) {
            return e && e.match(/[a-z_]{1,256}\/[a-z_]{1,256}/i);
          } }]);function t(e) {
          classCallCheck(this, t);var n = possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).call(this));return n.zoneName = e, n.valid = isValid(e), n;
        }return createClass(t, [{ key: "offsetName", value: function value(e, t) {
            var n = t.format,
                r = t.locale;return Util.parseZoneInfo(e, n, r, this.zoneName);
          } }, { key: "offset", value: function value(e) {
            var t = new Date(e),
                n = new Intl.DateTimeFormat("en-US", { hour12: !1, timeZone: this.zoneName, year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit" }),
                r = n.formatToParts ? partsOffset(n, t) : hackyOffset(n, t),
                i = slicedToArray(r, 6),
                a = i[0],
                o = i[1],
                s = i[2],
                u = i[3],
                l = i[4],
                c = i[5],
                d = Date.UTC(a, o - 1, s, u, l, c),
                f = t.valueOf();return (d - (f -= f % 1e3)) / 6e4;
          } }, { key: "equals", value: function value(e) {
            return "iana" === e.type && e.zoneName === this.zoneName;
          } }, { key: "type", get: function get() {
            return "iana";
          } }, { key: "name", get: function get() {
            return this.zoneName;
          } }, { key: "universal", get: function get() {
            return !1;
          } }, { key: "isValid", get: function get() {
            return this.valid;
          } }]), t;
      }(),
          singleton$1 = null;function hoursMinutesOffset(e) {
        var t = Math.trunc(e.fixed / 60),
            n = Math.abs(e.fixed % 60),
            r = (t > 0 ? "+" : "-") + Math.abs(t);return n > 0 ? r + ":" + Util.padStart(n, 2) : r;
      }var FixedOffsetZone = function (e) {
        inherits(t, Zone), createClass(t, null, [{ key: "instance", value: function value(e) {
            return 0 === e ? t.utcInstance : new t(e);
          } }, { key: "parseSpecifier", value: function value(e) {
            if (e) {
              var n = e.match(/^utc(?:([+-]\d{1,2})(?::(\d{2}))?)?$/i);if (n) return new t(Util.signedOffset(n[1], n[2]));
            }return null;
          } }, { key: "utcInstance", get: function get() {
            return null === singleton$1 && (singleton$1 = new t(0)), singleton$1;
          } }]);function t(e) {
          classCallCheck(this, t);var n = possibleConstructorReturn(this, (t.__proto__ || Object.getPrototypeOf(t)).call(this));return n.fixed = e, n;
        }return createClass(t, [{ key: "offsetName", value: function value() {
            return this.name;
          } }, { key: "offset", value: function value() {
            return this.fixed;
          } }, { key: "equals", value: function value(e) {
            return "fixed" === e.type && e.fixed === this.fixed;
          } }, { key: "type", get: function get() {
            return "fixed";
          } }, { key: "name", get: function get() {
            return 0 === this.fixed ? "UTC" : "UTC" + hoursMinutesOffset(this);
          } }, { key: "universal", get: function get() {
            return !0;
          } }, { key: "isValid", get: function get() {
            return !0;
          } }]), t;
      }(),
          Formats = function e() {
        classCallCheck(this, e);
      };Formats.DATE_SHORT = { year: "numeric", month: "numeric", day: "numeric" }, Formats.DATE_MED = { year: "numeric", month: "short", day: "numeric" }, Formats.DATE_FULL = { year: "numeric", month: "long", day: "numeric" }, Formats.DATE_HUGE = { year: "numeric", month: "long", day: "numeric", weekday: "long" }, Formats.TIME_SIMPLE = { hour: "numeric", minute: "2-digit" }, Formats.TIME_WITH_SECONDS = { hour: "numeric", minute: "2-digit", second: "2-digit" }, Formats.TIME_WITH_SHORT_OFFSET = { hour: "numeric", minute: "2-digit", second: "2-digit", timeZoneName: "short" }, Formats.TIME_WITH_LONG_OFFSET = { hour: "numeric", minute: "2-digit", second: "2-digit", timeZoneName: "long" }, Formats.TIME_24_SIMPLE = { hour: "numeric", minute: "2-digit", hour12: !1 }, Formats.TIME_24_WITH_SECONDS = { hour: "numeric", minute: "2-digit", second: "2-digit", hour12: !1 }, Formats.TIME_24_WITH_SHORT_OFFSET = { hour: "numeric", minute: "2-digit", second: "2-digit", hour12: !1, timeZoneName: "short" }, Formats.TIME_24_WITH_LONG_OFFSET = { hour: "numeric", minute: "2-digit", second: "2-digit", hour12: !1, timeZoneName: "long" }, Formats.DATETIME_SHORT = { year: "numeric", month: "numeric", day: "numeric", hour: "numeric", minute: "2-digit" }, Formats.DATETIME_SHORT_WITH_SECONDS = { year: "numeric", month: "numeric", day: "numeric", hour: "numeric", minute: "2-digit", second: "2-digit" }, Formats.DATETIME_MED = { year: "numeric", month: "short", day: "numeric", hour: "numeric", minute: "2-digit" }, Formats.DATETIME_MED_WITH_SECONDS = { year: "numeric", month: "short", day: "numeric", hour: "numeric", minute: "2-digit", second: "2-digit" }, Formats.DATETIME_FULL = { year: "numeric", month: "long", day: "numeric", hour: "numeric", minute: "2-digit", timeZoneName: "short" }, Formats.DATETIME_FULL_WITH_SECONDS = { year: "numeric", month: "long", day: "numeric", hour: "numeric", minute: "2-digit", second: "2-digit", timeZoneName: "short" }, Formats.DATETIME_HUGE = { year: "numeric", month: "long", day: "numeric", weekday: "long", hour: "numeric", minute: "2-digit", timeZoneName: "long" }, Formats.DATETIME_HUGE_WITH_SECONDS = { year: "numeric", month: "long", day: "numeric", weekday: "long", hour: "numeric", minute: "2-digit", second: "2-digit", timeZoneName: "long" };function stringify(e) {
        return JSON.stringify(e, Object.keys(e).sort());
      }var English = function () {
        function e() {
          classCallCheck(this, e);
        }return createClass(e, null, [{ key: "months", value: function value(t) {
            switch (t) {case "narrow":
                return e.monthsNarrow;case "short":
                return e.monthsShort;case "long":
                return e.monthsLong;case "numeric":
                return ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12"];case "2-digit":
                return ["01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "11", "12"];default:
                return null;}
          } }, { key: "weekdays", value: function value(t) {
            switch (t) {case "narrow":
                return e.weekdaysNarrow;case "short":
                return e.weekdaysShort;case "long":
                return e.weekdaysLong;case "numeric":
                return ["1", "2", "3", "4", "5", "6", "7"];default:
                return null;}
          } }, { key: "eras", value: function value(t) {
            switch (t) {case "narrow":
                return e.erasNarrow;case "short":
                return e.erasShort;case "long":
                return e.erasLong;default:
                return null;}
          } }, { key: "meridiemForDateTime", value: function value(t) {
            return e.meridiems[t.hour < 12 ? 0 : 1];
          } }, { key: "weekdayForDateTime", value: function value(t, n) {
            return e.weekdays(n)[t.weekday - 1];
          } }, { key: "monthForDateTime", value: function value(t, n) {
            return e.months(n)[t.month - 1];
          } }, { key: "eraForDateTime", value: function value(t, n) {
            return e.eras(n)[t.year < 0 ? 0 : 1];
          } }, { key: "formatString", value: function value(e) {
            var t = "EEEE, LLLL d, yyyy, h:mm a";switch (stringify(Util.pick(e, ["weekday", "era", "year", "month", "day", "hour", "minute", "second", "timeZoneName", "hour12"]))) {case stringify(Formats.DATE_SHORT):
                return "M/d/yyyy";case stringify(Formats.DATE_MED):
                return "LLL d, yyyy";case stringify(Formats.DATE_FULL):
                return "LLLL d, yyyy";case stringify(Formats.DATE_HUGE):
                return "EEEE, LLLL d, yyyy";case stringify(Formats.TIME_SIMPLE):
                return "h:mm a";case stringify(Formats.TIME_WITH_SECONDS):
                return "h:mm:ss a";case stringify(Formats.TIME_WITH_SHORT_OFFSET):case stringify(Formats.TIME_WITH_LONG_OFFSET):
                return "h:mm a";case stringify(Formats.TIME_24_SIMPLE):
                return "HH:mm";case stringify(Formats.TIME_24_WITH_SECONDS):
                return "HH:mm:ss";case stringify(Formats.TIME_24_WITH_SHORT_OFFSET):case stringify(Formats.TIME_24_WITH_LONG_OFFSET):
                return "HH:mm";case stringify(Formats.DATETIME_SHORT):
                return "M/d/yyyy, h:mm a";case stringify(Formats.DATETIME_MED):
                return "LLL d, yyyy, h:mm a";case stringify(Formats.DATETIME_FULL):
                return "LLLL d, yyyy, h:mm a";case stringify(Formats.DATETIME_HUGE):
                return t;case stringify(Formats.DATETIME_SHORT_WITH_SECONDS):
                return "M/d/yyyy, h:mm:ss a";case stringify(Formats.DATETIME_MED_WITH_SECONDS):
                return "LLL d, yyyy, h:mm:ss a";case stringify(Formats.DATETIME_FULL_WITH_SECONDS):
                return "LLLL d, yyyy, h:mm:ss a";case stringify(Formats.DATETIME_HUGE_WITH_SECONDS):
                return "EEEE, LLLL d, yyyy, h:mm:ss a";default:
                return t;}
          } }, { key: "monthsLong", get: function get() {
            return ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
          } }, { key: "monthsShort", get: function get() {
            return ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
          } }, { key: "monthsNarrow", get: function get() {
            return ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"];
          } }, { key: "weekdaysLong", get: function get() {
            return ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
          } }, { key: "weekdaysShort", get: function get() {
            return ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
          } }, { key: "weekdaysNarrow", get: function get() {
            return ["M", "T", "W", "T", "F", "S", "S"];
          } }, { key: "meridiems", get: function get() {
            return ["AM", "PM"];
          } }, { key: "erasLong", get: function get() {
            return ["Before Christ", "Anno Domini"];
          } }, { key: "erasShort", get: function get() {
            return ["BC", "AD"];
          } }, { key: "erasNarrow", get: function get() {
            return ["B", "A"];
          } }]), e;
      }();function stringifyTokens(e, t) {
        var n = "",
            r = !0,
            i = !1,
            a = void 0;try {
          for (var o, s = e[Symbol.iterator](); !(r = (o = s.next()).done); r = !0) {
            var u = o.value;u.literal ? n += u.val : n += t(u.val);
          }
        } catch (e) {
          i = !0, a = e;
        } finally {
          try {
            !r && s.return && s.return();
          } finally {
            if (i) throw a;
          }
        }return n;
      }var tokenToObject = { D: Formats.DATE_SHORT, DD: Formats.DATE_MED, DDD: Formats.DATE_FULL, DDDD: Formats.DATE_HUGE, t: Formats.TIME_SIMPLE, tt: Formats.TIME_WITH_SECONDS, ttt: Formats.TIME_WITH_SHORT_OFFSET, tttt: Formats.TIME_WITH_LONG_OFFSET, T: Formats.TIME_24_SIMPLE, TT: Formats.TIME_24_WITH_SECONDS, TTT: Formats.TIME_24_WITH_SHORT_OFFSET, TTTT: Formats.TIME_24_WITH_LONG_OFFSET, f: Formats.DATETIME_SHORT, ff: Formats.DATETIME_MED, fff: Formats.DATETIME_FULL, ffff: Formats.DATETIME_HUGE, F: Formats.DATETIME_SHORT_WITH_SECONDS, FF: Formats.DATETIME_MED_WITH_SECONDS, FFF: Formats.DATETIME_FULL_WITH_SECONDS, FFFF: Formats.DATETIME_HUGE_WITH_SECONDS },
          Formatter = function () {
        createClass(e, null, [{ key: "create", value: function value(t) {
            var n = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return new e(t, Object.assign({}, { round: !0 }, n));
          } }, { key: "parseFormat", value: function value(e) {
            for (var t = null, n = "", r = !1, i = [], a = 0; a < e.length; a++) {
              var o = e.charAt(a);"'" === o ? (n.length > 0 && i.push({ literal: r, val: n }), t = null, n = "", r = !r) : r ? n += o : o === t ? n += o : (n.length > 0 && i.push({ literal: !1, val: n }), n = o, t = o);
            }return n.length > 0 && i.push({ literal: r, val: n }), i;
          } }]);function e(t, n) {
          classCallCheck(this, e), this.opts = n, this.loc = t, this.systemLoc = null;
        }return createClass(e, [{ key: "formatWithSystemDefault", value: function value(e, t) {
            null === this.systemLoc && (this.systemLoc = this.loc.redefaultToSystem());return this.systemLoc.dtFormatter(e, Object.assign({}, this.opts, t)).format();
          } }, { key: "formatDateTime", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return this.loc.dtFormatter(e, Object.assign({}, this.opts, t)).format();
          } }, { key: "formatDateTimeParts", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return this.loc.dtFormatter(e, Object.assign({}, this.opts, t)).formatToParts();
          } }, { key: "resolvedOptions", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return this.loc.dtFormatter(e, Object.assign({}, this.opts, t)).resolvedOptions();
          } }, { key: "num", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : 0,
                n = Object.assign({}, this.opts);return t > 0 && (n.padTo = t), this.loc.numberFormatter(n).format(e);
          } }, { key: "formatDateTimeFromString", value: function value(t, n) {
            var r = this,
                i = "en" === this.loc.listingMode(),
                a = function a(e, n) {
              return r.loc.extract(t, e, n);
            },
                o = function o(e) {
              if (t.isOffsetFixed && 0 === t.offset && e.allowZ) return "Z";var n = Math.trunc(t.offset / 60),
                  i = Math.abs(t.offset % 60),
                  a = n >= 0 ? "+" : "-",
                  o = "" + a + Math.abs(n);switch (e.format) {case "short":
                  return "" + a + r.num(Math.abs(n), 2) + ":" + r.num(i, 2);case "narrow":
                  return i > 0 ? o + ":" + i : o;case "techie":
                  return "" + a + r.num(Math.abs(n), 2) + r.num(i, 2);default:
                  throw new RangeError("Value format " + e.format + " is out of range for property format");}
            },
                s = function s(e, n) {
              return i ? English.monthForDateTime(t, e) : a(n ? { month: e } : { month: e, day: "numeric" }, "month");
            },
                u = function u(e, n) {
              return i ? English.weekdayForDateTime(t, e) : a(n ? { weekday: e } : { weekday: e, month: "long", day: "numeric" }, "weekday");
            },
                l = function l(e) {
              return i ? English.eraForDateTime(t, e) : a({ era: e }, "era");
            };return stringifyTokens(e.parseFormat(n), function (e) {
              var n = r.loc.outputCalendar;switch (e) {case "S":
                  return r.num(t.millisecond);case "u":case "SSS":
                  return r.num(t.millisecond, 3);case "s":
                  return r.num(t.second);case "ss":
                  return r.num(t.second, 2);case "m":
                  return r.num(t.minute);case "mm":
                  return r.num(t.minute, 2);case "h":
                  return r.num(t.hour % 12 == 0 ? 12 : t.hour % 12);case "hh":
                  return r.num(t.hour % 12 == 0 ? 12 : t.hour % 12, 2);case "H":
                  return r.num(t.hour);case "HH":
                  return r.num(t.hour, 2);case "Z":
                  return o({ format: "narrow", allowZ: !0 });case "ZZ":
                  return o({ format: "short", allowZ: !0 });case "ZZZ":
                  return o({ format: "techie", allowZ: !1 });case "ZZZZ":
                  return t.offsetNameShort;case "ZZZZZ":
                  return t.offsetNameLong;case "z":
                  return t.zoneName;case "a":
                  return i ? English.meridiemForDateTime(t) : a({ hour: "numeric", hour12: !0 }, "dayperiod");case "d":
                  return n ? a({ day: "numeric" }, "day") : r.num(t.day);case "dd":
                  return n ? a({ day: "2-digit" }, "day") : r.num(t.day, 2);case "c":
                  return r.num(t.weekday);case "ccc":
                  return u("short", !0);case "cccc":
                  return u("long", !0);case "ccccc":
                  return u("narrow", !0);case "E":
                  return r.num(t.weekday);case "EEE":
                  return u("short", !1);case "EEEE":
                  return u("long", !1);case "EEEEE":
                  return u("narrow", !1);case "L":
                  return n ? a({ month: "numeric", day: "numeric" }, "month") : r.num(t.month);case "LL":
                  return n ? a({ month: "2-digit", day: "numeric" }, "month") : r.num(t.month, 2);case "LLL":
                  return s("short", !0);case "LLLL":
                  return s("long", !0);case "LLLLL":
                  return s("narrow", !0);case "M":
                  return n ? a({ month: "numeric" }, "month") : r.num(t.month);case "MM":
                  return n ? a({ month: "2-digit" }, "month") : r.num(t.month, 2);case "MMM":
                  return s("short", !1);case "MMMM":
                  return s("long", !1);case "MMMMM":
                  return s("narrow", !1);case "y":
                  return n ? a({ year: "numeric" }, "year") : r.num(t.year);case "yy":
                  return n ? a({ year: "2-digit" }, "year") : r.num(t.year.toString().slice(-2), 2);case "yyyy":
                  return n ? a({ year: "numeric" }, "year") : r.num(t.year, 4);case "yyyyyy":
                  return n ? a({ year: "numeric" }, "year") : r.num(t.year, 6);case "G":
                  return l("short");case "GG":
                  return l("long");case "GGGGG":
                  return l("narrow");case "kk":
                  return r.num(t.weekYear.toString().slice(-2), 2);case "kkkk":
                  return r.num(t.weekYear, 4);case "W":
                  return r.num(t.weekNumber);case "WW":
                  return r.num(t.weekNumber, 2);case "o":
                  return r.num(t.ordinal);case "ooo":
                  return r.num(t.ordinal, 3);default:
                  return function (e) {
                    var n = tokenToObject[e];return n ? r.formatWithSystemDefault(t, n) : e;
                  }(e);}
            });
          } }, { key: "formatDurationFromString", value: function value(t, n) {
            var r = this,
                i = function i(e) {
              switch (e[0]) {case "S":
                  return "millisecond";case "s":
                  return "second";case "m":
                  return "minute";case "h":
                  return "hour";case "d":
                  return "day";case "M":
                  return "month";case "y":
                  return "year";default:
                  return null;}
            },
                a = e.parseFormat(n),
                o = a.reduce(function (e, t) {
              var n = t.literal,
                  r = t.val;return n ? e : e.concat(r);
            }, []),
                s = t.shiftTo.apply(t, toConsumableArray(o.map(i).filter(function (e) {
              return e;
            })));return stringifyTokens(a, (u = s, function (e) {
              var t = i(e);return t ? r.num(u.get(t), e.length) : e;
            }));var u;
          } }]), e;
      }(),
          sysLocaleCache = null;function systemLocale() {
        return sysLocaleCache || (sysLocaleCache = Util.hasIntl() ? new Intl.DateTimeFormat().resolvedOptions().locale : "en-US");
      }function intlConfigString(e, t, n) {
        return Util.hasIntl() ? (e = Array.isArray(e) ? e : [e], (n || t) && (e = e.map(function (e) {
          return e += "-u", n && (e += "-ca-" + n), t && (e += "-nu-" + t), e;
        })), e) : [];
      }function mapMonths(e) {
        for (var t = [], n = 1; n <= 12; n++) {
          var r = DateTime.utc(2016, n, 1);t.push(e(r));
        }return t;
      }function mapWeekdays(e) {
        for (var t = [], n = 1; n <= 7; n++) {
          var r = DateTime.utc(2016, 11, 13 + n);t.push(e(r));
        }return t;
      }function listStuff(e, t, n, r, i) {
        var a = e.listingMode(n);return "error" === a ? null : "en" === a ? r(t) : i(t);
      }var PolyNumberFormatter = function () {
        function e(t) {
          classCallCheck(this, e), this.padTo = t.padTo || 0, this.round = t.round || !1;
        }return createClass(e, [{ key: "format", value: function value(e) {
            var t = this.round ? Math.round(e) : e;return Util.padStart(t.toString(), this.padTo);
          } }]), e;
      }(),
          PolyDateFormatter = function () {
        function e(t, n, r) {
          classCallCheck(this, e), this.opts = r, this.hasIntl = Util.hasIntl();var i = void 0;if (t.zone.universal ? (this.dt = 0 === t.offset ? t : DateTime.fromMillis(t.ts + 60 * t.offset * 1e3), i = "UTC") : "local" === t.zone.type ? this.dt = t : (this.dt = t, i = t.zone.name), this.hasIntl) {
            var a = Object.assign({}, this.opts);i && (a.timeZone = i), this.dtf = new Intl.DateTimeFormat(n, a);
          }
        }return createClass(e, [{ key: "format", value: function value() {
            if (this.hasIntl) return this.dtf.format(this.dt.toJSDate());var e = English.formatString(this.opts),
                t = Locale.create("en-US");return Formatter.create(t).formatDateTimeFromString(this.dt, e);
          } }, { key: "formatToParts", value: function value() {
            return this.hasIntl && Util.hasFormatToParts() ? this.dtf.formatToParts(this.dt.toJSDate()) : [];
          } }, { key: "resolvedOptions", value: function value() {
            return this.hasIntl ? this.dtf.resolvedOptions() : { locale: "en-US", numberingSystem: "latn", outputCalendar: "gregory" };
          } }]), e;
      }(),
          Locale = function () {
        createClass(e, null, [{ key: "fromOpts", value: function value(t) {
            return e.create(t.locale, t.numberingSystem, t.outputCalendar, t.defaultToEN);
          } }, { key: "create", value: function value(t, n, r) {
            var i = arguments.length > 3 && void 0 !== arguments[3] && arguments[3],
                a = t || Settings.defaultLocale;return new e(a || (i ? "en-US" : systemLocale()), n || Settings.defaultNumberingSystem, r || Settings.defaultOutputCalendar, a);
          } }, { key: "resetCache", value: function value() {
            sysLocaleCache = null;
          } }, { key: "fromObject", value: function value() {
            var t = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {},
                n = t.locale,
                r = t.numberingSystem,
                i = t.outputCalendar;return e.create(n, r, i);
          } }]);function e(t, n, r, i) {
          classCallCheck(this, e), this.locale = t, this.numberingSystem = n, this.outputCalendar = r, this.intl = intlConfigString(this.locale, this.numberingSystem, this.outputCalendar), this.weekdaysCache = { format: {}, standalone: {} }, this.monthsCache = { format: {}, standalone: {} }, this.meridiemCache = null, this.eraCache = {}, this.specifiedLocale = i;
        }return createClass(e, [{ key: "listingMode", value: function value() {
            var e = !(arguments.length > 0 && void 0 !== arguments[0]) || arguments[0],
                t = Util.hasIntl(),
                n = t && Util.hasFormatToParts(),
                r = "en" === this.locale || "en-us" === this.locale.toLowerCase() || t && Intl.DateTimeFormat(this.intl).resolvedOptions().locale.startsWith("en-us"),
                i = !(null !== this.numberingSystem && "latn" !== this.numberingSystem || null !== this.outputCalendar && "gregory" !== this.outputCalendar);return n || r && i || e ? !n || r && i ? "en" : "intl" : "error";
          } }, { key: "clone", value: function value(t) {
            return t && 0 !== Object.getOwnPropertyNames(t).length ? e.create(t.locale || this.specifiedLocale, t.numberingSystem || this.numberingSystem, t.outputCalendar || this.outputCalendar, t.defaultToEN || !1) : this;
          } }, { key: "redefaultToEN", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {};return this.clone(Object.assign({}, e, { defaultToEN: !0 }));
          } }, { key: "redefaultToSystem", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {};return this.clone(Object.assign({}, e, { defaultToEN: !1 }));
          } }, { key: "months", value: function value(e) {
            var t = this,
                n = arguments.length > 1 && void 0 !== arguments[1] && arguments[1],
                r = !(arguments.length > 2 && void 0 !== arguments[2]) || arguments[2];return listStuff(this, e, r, English.months, function () {
              var r = n ? { month: e, day: "numeric" } : { month: e },
                  i = n ? "format" : "standalone";return t.monthsCache[i][e] || (t.monthsCache[i][e] = mapMonths(function (e) {
                return t.extract(e, r, "month");
              })), t.monthsCache[i][e];
            });
          } }, { key: "weekdays", value: function value(e) {
            var t = this,
                n = arguments.length > 1 && void 0 !== arguments[1] && arguments[1],
                r = !(arguments.length > 2 && void 0 !== arguments[2]) || arguments[2];return listStuff(this, e, r, English.weekdays, function () {
              var r = n ? { weekday: e, year: "numeric", month: "long", day: "numeric" } : { weekday: e },
                  i = n ? "format" : "standalone";return t.weekdaysCache[i][e] || (t.weekdaysCache[i][e] = mapWeekdays(function (e) {
                return t.extract(e, r, "weekday");
              })), t.weekdaysCache[i][e];
            });
          } }, { key: "meridiems", value: function value() {
            var e = this;return listStuff(this, void 0, !(arguments.length > 0 && void 0 !== arguments[0]) || arguments[0], function () {
              return English.meridiems;
            }, function () {
              if (!e.meridiemCache) {
                var t = { hour: "numeric", hour12: !0 };e.meridiemCache = [DateTime.utc(2016, 11, 13, 9), DateTime.utc(2016, 11, 13, 19)].map(function (n) {
                  return e.extract(n, t, "dayperiod");
                });
              }return e.meridiemCache;
            });
          } }, { key: "eras", value: function value(e) {
            var t = this,
                n = !(arguments.length > 1 && void 0 !== arguments[1]) || arguments[1];return listStuff(this, e, n, English.eras, function () {
              var n = { era: e };return t.eraCache[e] || (t.eraCache[e] = [DateTime.utc(-40, 1, 1), DateTime.utc(2017, 1, 1)].map(function (e) {
                return t.extract(e, n, "era");
              })), t.eraCache[e];
            });
          } }, { key: "extract", value: function value(e, t, n) {
            var r = this.dtFormatter(e, t).formatToParts().find(function (e) {
              return e.type.toLowerCase() === n;
            });return r ? r.value : null;
          } }, { key: "numberFormatter", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {},
                t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};if (Util.hasIntl()) {
              var n = Object.assign({ useGrouping: !1 }, t);return e.padTo > 0 && (n.minimumIntegerDigits = e.padTo), e.round && (n.maximumFractionDigits = 0), new Intl.NumberFormat(this.intl, n);
            }return new PolyNumberFormatter(e);
          } }, { key: "dtFormatter", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return new PolyDateFormatter(e, this.intl, t);
          } }, { key: "equals", value: function value(e) {
            return this.locale === e.locale && this.numberingSystem === e.numberingSystem && this.outputCalendar === e.outputCalendar;
          } }]), e;
      }(),
          now = function now() {
        return new Date().valueOf();
      },
          defaultZone = null,
          defaultLocale = null,
          defaultNumberingSystem = null,
          defaultOutputCalendar = null,
          throwOnInvalid = !1,
          Settings = function () {
        function e() {
          classCallCheck(this, e);
        }return createClass(e, null, [{ key: "resetCaches", value: function value() {
            Locale.resetCache();
          } }, { key: "now", get: function get() {
            return now;
          }, set: function set(e) {
            now = e;
          } }, { key: "defaultZoneName", get: function get() {
            return (defaultZone || LocalZone.instance).name;
          }, set: function set(e) {
            defaultZone = Util.normalizeZone(e);
          } }, { key: "defaultZone", get: function get() {
            return defaultZone || LocalZone.instance;
          } }, { key: "defaultLocale", get: function get() {
            return defaultLocale;
          }, set: function set(e) {
            defaultLocale = e;
          } }, { key: "defaultNumberingSystem", get: function get() {
            return defaultNumberingSystem;
          }, set: function set(e) {
            defaultNumberingSystem = e;
          } }, { key: "defaultOutputCalendar", get: function get() {
            return defaultOutputCalendar;
          }, set: function set(e) {
            defaultOutputCalendar = e;
          } }, { key: "throwOnInvalid", get: function get() {
            return throwOnInvalid;
          }, set: function set(e) {
            throwOnInvalid = e;
          } }]), e;
      }(),
          Util = function () {
        function e() {
          classCallCheck(this, e);
        }return createClass(e, null, [{ key: "isUndefined", value: function value(e) {
            return void 0 === e;
          } }, { key: "isNumber", value: function value(e) {
            return "number" == typeof e;
          } }, { key: "isString", value: function value(e) {
            return "string" == typeof e;
          } }, { key: "isDate", value: function value(e) {
            return "[object Date]" === Object.prototype.toString.call(e);
          } }, { key: "maybeArray", value: function value(e) {
            return Array.isArray(e) ? e : [e];
          } }, { key: "bestBy", value: function value(e, t, n) {
            return e.reduce(function (e, r) {
              var i = [t(r), r];return e && n.apply(null, [e[0], i[0]]) === e[0] ? e : i;
            }, null)[1];
          } }, { key: "pick", value: function value(e, t) {
            return t.reduce(function (t, n) {
              return t[n] = e[n], t;
            }, {});
          } }, { key: "numberBetween", value: function value(t, n, r) {
            return e.isNumber(t) && t >= n && t <= r;
          } }, { key: "padStart", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : 2;return ("0".repeat(t) + e).slice(-t);
          } }, { key: "parseMillis", value: function value(e) {
            if (e) {
              var t = 1e3 * parseFloat("0." + e);return Math.round(t);
            }return 0;
          } }, { key: "isLeapYear", value: function value(e) {
            return e % 4 == 0 && (e % 100 != 0 || e % 400 == 0);
          } }, { key: "daysInYear", value: function value(t) {
            return e.isLeapYear(t) ? 366 : 365;
          } }, { key: "daysInMonth", value: function value(t, n) {
            return 2 === n ? e.isLeapYear(t) ? 29 : 28 : [31, null, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][n - 1];
          } }, { key: "untruncateYear", value: function value(e) {
            return e > 99 ? e : e > 60 ? 1900 + e : 2e3 + e;
          } }, { key: "parseZoneInfo", value: function value(t, n, r) {
            var i = arguments.length > 3 && void 0 !== arguments[3] ? arguments[3] : null,
                a = new Date(t),
                o = { hour12: !1, year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit" };i && (o.timeZone = i);var s = Object.assign({ timeZoneName: n }, o),
                u = e.hasIntl();if (u && e.hasFormatToParts()) {
              var l = new Intl.DateTimeFormat(r, s).formatToParts(a).find(function (e) {
                return "timezonename" === e.type.toLowerCase();
              });return l ? l.value : null;
            }if (u) {
              var c = new Intl.DateTimeFormat(r, o).format(a);return new Intl.DateTimeFormat(r, s).format(a).substring(c.length).replace(/^[, ]+/, "");
            }return null;
          } }, { key: "signedOffset", value: function value(e, t) {
            var n = parseInt(e, 10) || 0,
                r = parseInt(t, 10) || 0;return 60 * n + (n < 0 ? -r : r);
          } }, { key: "friendlyDuration", value: function value(t) {
            if (e.isNumber(t)) return Duration.fromMillis(t);if (t instanceof Duration) return t;if (t instanceof Object) return Duration.fromObject(t);throw new InvalidArgumentError("Unknown duration argument");
          } }, { key: "friendlyDateTime", value: function value(t) {
            if (t instanceof DateTime) return t;if (t.valueOf && e.isNumber(t.valueOf())) return DateTime.fromJSDate(t);if (t instanceof Object) return DateTime.fromObject(t);throw new InvalidArgumentError("Unknown datetime argument");
          } }, { key: "normalizeZone", value: function value(t) {
            if (e.isUndefined(t) || null === t) return LocalZone.instance;if (t instanceof Zone) return t;if (e.isString(t)) {
              var n = t.toLowerCase();return "local" === n ? LocalZone.instance : "utc" === n ? FixedOffsetZone.utcInstance : IANAZone.isValidSpecier(n) ? new IANAZone(t) : FixedOffsetZone.parseSpecifier(n) || Settings.defaultZone;
            }return e.isNumber(t) ? FixedOffsetZone.instance(t) : "object" === (void 0 === t ? "undefined" : _typeof(t)) && t.offset ? t : Settings.defaultZone;
          } }, { key: "normalizeObject", value: function value(t, n) {
            var r = arguments.length > 2 && void 0 !== arguments[2] && arguments[2],
                i = {};for (var a in t) {
              if (t.hasOwnProperty(a)) {
                var o = t[a];if (null !== o && !e.isUndefined(o) && !Number.isNaN(o)) {
                  var s = n(a, r);s && (i[s] = o);
                }
              }
            }return i;
          } }, { key: "timeObject", value: function value(t) {
            return e.pick(t, ["hour", "minute", "second", "millisecond"]);
          } }, { key: "hasIntl", value: function value() {
            return "undefined" != typeof Intl && Intl.DateTimeFormat;
          } }, { key: "hasFormatToParts", value: function value() {
            return !e.isUndefined(Intl.DateTimeFormat.prototype.formatToParts);
          } }]), e;
      }();function combineRegexes() {
        for (var e = arguments.length, t = Array(e), n = 0; n < e; n++) {
          t[n] = arguments[n];
        }var r = t.reduce(function (e, t) {
          return e + t.source;
        }, "");return RegExp("^" + r + "$");
      }function combineExtractors() {
        for (var e = arguments.length, t = Array(e), n = 0; n < e; n++) {
          t[n] = arguments[n];
        }return function (e) {
          return t.reduce(function (t, n) {
            var r = slicedToArray(t, 3),
                i = r[0],
                a = r[1],
                o = r[2],
                s = n(e, o),
                u = slicedToArray(s, 3),
                l = u[0],
                c = u[1],
                d = u[2];return [Object.assign(i, l), a || c, d];
          }, [{}, null, 1]).slice(0, 2);
        };
      }function parse(e) {
        if (null == e) return [null, null];for (var t = arguments.length, n = Array(t > 1 ? t - 1 : 0), r = 1; r < t; r++) {
          n[r - 1] = arguments[r];
        }var i = !0,
            a = !1,
            o = void 0;try {
          for (var s, u = n[Symbol.iterator](); !(i = (s = u.next()).done); i = !0) {
            var l = s.value,
                c = slicedToArray(l, 2),
                d = c[0],
                f = c[1],
                m = d.exec(e);if (m) return f(m);
          }
        } catch (e) {
          a = !0, o = e;
        } finally {
          try {
            !i && u.return && u.return();
          } finally {
            if (a) throw o;
          }
        }return [null, null];
      }function simpleParse() {
        for (var e = arguments.length, t = Array(e), n = 0; n < e; n++) {
          t[n] = arguments[n];
        }return function (e, n) {
          var r = {},
              i = void 0;for (i = 0; i < t.length; i++) {
            r[t[i]] = parseInt(e[n + i]);
          }return [r, null, n + i];
        };
      }var offsetRegex = /(?:(Z)|([+-]\d\d)(?::?(\d\d))?)/,
          isoTimeBaseRegex = /(\d\d)(?::?(\d\d)(?::?(\d\d)(?:[.,](\d{1,9}))?)?)?/,
          isoTimeRegex = RegExp("" + isoTimeBaseRegex.source + offsetRegex.source + "?"),
          isoTimeExtensionRegex = RegExp("(?:T" + isoTimeRegex.source + ")?"),
          isoYmdRegex = /([+-]\d{6}|\d{4})(?:-?(\d\d)(?:-?(\d\d))?)?/,
          isoWeekRegex = /(\d{4})-?W(\d\d)-?(\d)/,
          isoOrdinalRegex = /(\d{4})-?(\d{3})/,
          extractISOWeekData = simpleParse("weekYear", "weekNumber", "weekDay"),
          extractISOOrdinalData = simpleParse("year", "ordinal"),
          sqlYmdRegex = /(\d{4})-(\d\d)-(\d\d)/,
          sqlTimeRegex = RegExp(isoTimeBaseRegex.source + " ?(?:" + offsetRegex.source + "|([a-zA-Z_]{1,256}/[a-zA-Z_]{1,256}))?"),
          sqlTimeExtensionRegex = RegExp("(?: " + sqlTimeRegex.source + ")?");function extractISOYmd(e, t) {
        return [{ year: parseInt(e[t]), month: parseInt(e[t + 1]) || 1, day: parseInt(e[t + 2]) || 1 }, null, t + 3];
      }function extractISOTime(e, t) {
        return [{ hour: parseInt(e[t]) || 0, minute: parseInt(e[t + 1]) || 0, second: parseInt(e[t + 2]) || 0, millisecond: Util.parseMillis(e[t + 3]) }, null, t + 4];
      }function extractISOOffset(e, t) {
        var n = !e[t] && !e[t + 1],
            r = Util.signedOffset(e[t + 1], e[t + 2]);return [{}, n ? null : FixedOffsetZone.instance(r), t + 3];
      }function extractIANAZone(e, t) {
        return [{}, e[t] ? new IANAZone(e[t]) : null, t + 1];
      }var isoDuration = /^P(?:(?:(\d{1,9})Y)?(?:(\d{1,9})M)?(?:(\d{1,9})D)?(?:T(?:(\d{1,9})H)?(?:(\d{1,9})M)?(?:(\d{1,9})S)?)?|(\d{1,9})W)$/;function extractISODuration(e) {
        var t = slicedToArray(e, 8),
            n = t[1],
            r = t[2],
            i = t[3],
            a = t[4],
            o = t[5],
            s = t[6],
            u = t[7];return { years: parseInt(n), months: parseInt(r), weeks: parseInt(u), days: parseInt(i), hours: parseInt(a), minutes: parseInt(o), seconds: parseInt(s) };
      }var obsOffsets = { GMT: 0, EDT: -240, EST: -300, CDT: -300, CST: -360, MDT: -360, MST: -420, PDT: -420, PST: -480 };function fromStrings(e, t, n, r, i, a, o) {
        var s = { year: 2 === t.length ? Util.untruncateYear(parseInt(t)) : parseInt(t), month: 2 === n.length ? parseInt(n, 10) : English.monthsShort.indexOf(n) + 1, day: parseInt(r), hour: parseInt(i), minute: parseInt(a) };return o && (s.second = parseInt(o)), e && (s.weekday = e.length > 3 ? English.weekdaysLong.indexOf(e) + 1 : English.weekdaysShort.indexOf(e) + 1), s;
      }var rfc2822 = /^(?:(Mon|Tue|Wed|Thu|Fri|Sat|Sun),\s)?(\d{1,2})\s(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s(\d{2,4})\s(\d\d):(\d\d)(?::(\d\d))?\s(?:(UT|GMT|[ECMP][SD]T)|([Zz])|(?:([+-]\d\d)(\d\d)))$/;function extractRFC2822(e) {
        var t = slicedToArray(e, 12),
            n = t[1],
            r = t[2],
            i = t[3],
            a = t[4],
            o = t[5],
            s = t[6],
            u = t[7],
            l = t[8],
            c = t[9],
            d = t[10],
            f = t[11],
            m = fromStrings(n, a, i, r, o, s, u),
            h = void 0;return h = l ? obsOffsets[l] : c ? 0 : Util.signedOffset(d, f), [m, new FixedOffsetZone(h)];
      }function preprocessRFC2822(e) {
        return e.replace(/\([^)]*\)|[\n\t]/g, " ").replace(/(\s\s+)/g, " ").trim();
      }var rfc1123 = /^(Mon|Tue|Wed|Thu|Fri|Sat|Sun), (\d\d) (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) (\d{4}) (\d\d):(\d\d):(\d\d) GMT$/,
          rfc850 = /^(Monday|Tuesday|Wedsday|Thursday|Friday|Saturday|Sunday), (\d\d)-(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)-(\d\d) (\d\d):(\d\d):(\d\d) GMT$/,
          ascii = /^(Mon|Tue|Wed|Thu|Fri|Sat|Sun) (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) ( \d|\d\d) (\d\d):(\d\d):(\d\d) (\d{4})$/;function extractRFC1123Or850(e) {
        var t = slicedToArray(e, 8),
            n = t[1],
            r = t[2],
            i = t[3];return [fromStrings(n, t[4], i, r, t[5], t[6], t[7]), FixedOffsetZone.utcInstance];
      }function extractASCII(e) {
        var t = slicedToArray(e, 8),
            n = t[1],
            r = t[2],
            i = t[3],
            a = t[4],
            o = t[5],
            s = t[6];return [fromStrings(n, t[7], r, i, a, o, s), FixedOffsetZone.utcInstance];
      }var RegexParser = function () {
        function e() {
          classCallCheck(this, e);
        }return createClass(e, null, [{ key: "parseISODate", value: function value(e) {
            return parse(e, [combineRegexes(isoYmdRegex, isoTimeExtensionRegex), combineExtractors(extractISOYmd, extractISOTime, extractISOOffset)], [combineRegexes(isoWeekRegex, isoTimeExtensionRegex), combineExtractors(extractISOWeekData, extractISOTime, extractISOOffset)], [combineRegexes(isoOrdinalRegex, isoTimeExtensionRegex), combineExtractors(extractISOOrdinalData, extractISOTime)], [combineRegexes(isoTimeRegex), combineExtractors(extractISOTime, extractISOOffset)]);
          } }, { key: "parseRFC2822Date", value: function value(e) {
            return parse(preprocessRFC2822(e), [rfc2822, extractRFC2822]);
          } }, { key: "parseHTTPDate", value: function value(e) {
            return parse(e, [rfc1123, extractRFC1123Or850], [rfc850, extractRFC1123Or850], [ascii, extractASCII]);
          } }, { key: "parseISODuration", value: function value(e) {
            return parse(e, [isoDuration, extractISODuration]);
          } }, { key: "parseSQL", value: function value(e) {
            return parse(e, [combineRegexes(sqlYmdRegex, sqlTimeExtensionRegex), combineExtractors(extractISOYmd, extractISOTime, extractISOOffset, extractIANAZone)], [combineRegexes(sqlTimeRegex), combineExtractors(extractISOTime, extractISOOffset, extractIANAZone)]);
          } }]), e;
      }(),
          INVALID$1 = "Invalid Duration",
          lowOrderMatrix = { weeks: { days: 7, hours: 168, minutes: 10080, seconds: 604800, milliseconds: 6048e5 }, days: { hours: 24, minutes: 1440, seconds: 86400, milliseconds: 864e5 }, hours: { minutes: 60, seconds: 3600, milliseconds: 36e5 }, minutes: { seconds: 60, milliseconds: 6e4 }, seconds: { milliseconds: 1e3 } },
          casualMatrix = Object.assign({ years: { months: 12, weeks: 52, days: 365, hours: 8760, minutes: 525600, seconds: 31536e3, milliseconds: 31536e6 }, months: { weeks: 4, days: 30, hours: 720, minutes: 43200, seconds: 2592e3, milliseconds: 2592e6 } }, lowOrderMatrix),
          daysInYearAccurate = 365.2425,
          daysInMonthAccurate = 30.436875,
          accurateMatrix = Object.assign({ years: { months: 12, weeks: daysInYearAccurate / 7, days: daysInYearAccurate, hours: 24 * daysInYearAccurate, minutes: 24 * daysInYearAccurate * 60, seconds: 24 * daysInYearAccurate * 60 * 60, milliseconds: 24 * daysInYearAccurate * 60 * 60 * 1e3 }, months: { weeks: daysInMonthAccurate / 7, days: daysInMonthAccurate, hours: 24 * daysInYearAccurate, minutes: 24 * daysInYearAccurate * 60, seconds: 24 * daysInYearAccurate * 60 * 60, milliseconds: 24 * daysInYearAccurate * 60 * 60 * 1e3 } }, lowOrderMatrix),
          orderedUnits$1 = ["years", "months", "weeks", "days", "hours", "minutes", "seconds", "milliseconds"];function clone$1(e, t) {
        var n = { values: arguments.length > 2 && void 0 !== arguments[2] && arguments[2] ? t.values : Object.assign({}, e.values, t.values || {}), loc: e.loc.clone(t.loc), conversionAccuracy: t.conversionAccuracy || e.conversionAccuracy };return new Duration(n);
      }function isHighOrderNegative(e) {
        var t = !0,
            n = !1,
            r = void 0;try {
          for (var i, a = orderedUnits$1[Symbol.iterator](); !(t = (i = a.next()).done); t = !0) {
            var o = i.value;if (e[o]) return e[o] < 0;
          }
        } catch (e) {
          n = !0, r = e;
        } finally {
          try {
            !t && a.return && a.return();
          } finally {
            if (n) throw r;
          }
        }return !1;
      }var Duration = function () {
        function e(t) {
          classCallCheck(this, e);var n = "longterm" === t.conversionAccuracy || !1;this.values = t.values, this.loc = t.loc || Locale.create(), this.conversionAccuracy = n ? "longterm" : "casual", this.invalid = t.invalidReason || null, this.matrix = n ? accurateMatrix : casualMatrix;
        }return createClass(e, [{ key: "toFormat", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return this.isValid ? Formatter.create(this.loc, t).formatDurationFromString(this, e) : INVALID$1;
          } }, { key: "toObject", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {};if (!this.isValid) return {};var t = Object.assign({}, this.values);return e.includeConfig && (t.conversionAccuracy = this.conversionAccuracy, t.numberingSystem = this.loc.numberingSystem, t.locale = this.loc.locale), t;
          } }, { key: "toISO", value: function value() {
            if (!this.isValid) return null;var e = "P",
                t = this.normalize();return (t = isHighOrderNegative(t.values) ? t.negate() : t).years > 0 && (e += t.years + "Y"), t.months > 0 && (e += t.months + "M"), (t.days > 0 || t.weeks > 0) && (e += t.days + 7 * t.weeks + "D"), (t.hours > 0 || t.minutes > 0 || t.seconds > 0 || t.milliseconds > 0) && (e += "T"), t.hours > 0 && (e += t.hours + "H"), t.minutes > 0 && (e += t.minutes + "M"), t.seconds > 0 && (e += t.seconds + "S"), e;
          } }, { key: "toJSON", value: function value() {
            return this.toISO();
          } }, { key: "toString", value: function value() {
            return this.toISO();
          } }, { key: "inspect", value: function value() {
            return this.isValid ? "Duration {\n  values: " + this.toISO() + ",\n  locale: " + this.locale + ",\n  conversionAccuracy: " + this.conversionAccuracy + " }" : "Duration { Invalid, reason: " + this.invalidReason + " }";
          } }, { key: "plus", value: function value(e) {
            if (!this.isValid) return this;var t = Util.friendlyDuration(e),
                n = {},
                r = !0,
                i = !1,
                a = void 0;try {
              for (var o, s = orderedUnits$1[Symbol.iterator](); !(r = (o = s.next()).done); r = !0) {
                var u = o.value,
                    l = t.get(u) + this.get(u);0 !== l && (n[u] = l);
              }
            } catch (e) {
              i = !0, a = e;
            } finally {
              try {
                !r && s.return && s.return();
              } finally {
                if (i) throw a;
              }
            }return clone$1(this, { values: n }, !0);
          } }, { key: "minus", value: function value(e) {
            if (!this.isValid) return this;var t = Util.friendlyDuration(e);return this.plus(t.negate());
          } }, { key: "get", value: function value(t) {
            return this[e.normalizeUnit(t)];
          } }, { key: "set", value: function value(t) {
            return clone$1(this, { values: Object.assign(this.values, Util.normalizeObject(t, e.normalizeUnit)) });
          } }, { key: "reconfigure", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {},
                t = e.locale,
                n = e.numberingSystem,
                r = e.conversionAccuracy,
                i = { loc: this.loc.clone({ locale: t, numberingSystem: n }) };return r && (i.conversionAccuracy = r), clone$1(this, i);
          } }, { key: "as", value: function value(e) {
            return this.isValid ? this.shiftTo(e).get(e) : NaN;
          } }, { key: "normalize", value: function value() {
            if (!this.isValid) return this;var e = isHighOrderNegative(this.values),
                t = e ? this.negate() : this,
                n = t.shiftTo.apply(t, toConsumableArray(Object.keys(this.values)));return e ? n.negate() : n;
          } }, { key: "shiftTo", value: function value() {
            for (var t = arguments.length, n = Array(t), r = 0; r < t; r++) {
              n[r] = arguments[r];
            }if (!this.isValid) return this;if (0 === n.length) return this;n = n.map(function (t) {
              return e.normalizeUnit(t);
            });var i = {},
                a = {},
                o = this.toObject(),
                s = void 0,
                u = !0,
                l = !1,
                c = void 0;try {
              for (var d, f = orderedUnits$1[Symbol.iterator](); !(u = (d = f.next()).done); u = !0) {
                var m = d.value;if (n.indexOf(m) >= 0) {
                  s = m;var h = 0;for (var y in a) {
                    a.hasOwnProperty(y) && (h += this.matrix[y][m] * a[y], a[y] = 0);
                  }Util.isNumber(o[m]) && (h += o[m]);var v = Math.trunc(h);i[m] = v, a[m] = h - v;for (var g in o) {
                    if (orderedUnits$1.indexOf(g) > orderedUnits$1.indexOf(m)) {
                      var T = this.matrix[m][g],
                          k = Math.floor(o[g] / T);i[m] += k, o[g] -= k * T;
                    }
                  }
                } else Util.isNumber(o[m]) && (a[m] = o[m]);
              }
            } catch (e) {
              l = !0, c = e;
            } finally {
              try {
                !u && f.return && f.return();
              } finally {
                if (l) throw c;
              }
            }if (s) for (var p in a) {
              a.hasOwnProperty(p) && a[p] > 0 && (i[s] += p === s ? a[p] : a[p] / this.matrix[s][p]);
            }return clone$1(this, { values: i }, !0);
          } }, { key: "negate", value: function value() {
            if (!this.isValid) return this;var e = {},
                t = !0,
                n = !1,
                r = void 0;try {
              for (var i, a = Object.keys(this.values)[Symbol.iterator](); !(t = (i = a.next()).done); t = !0) {
                var o = i.value;e[o] = -this.values[o];
              }
            } catch (e) {
              n = !0, r = e;
            } finally {
              try {
                !t && a.return && a.return();
              } finally {
                if (n) throw r;
              }
            }return clone$1(this, { values: e }, !0);
          } }, { key: "equals", value: function value(e) {
            if (!this.isValid || !e.isValid) return !1;if (!this.loc.equals(e.loc)) return !1;var t = !0,
                n = !1,
                r = void 0;try {
              for (var i, a = orderedUnits$1[Symbol.iterator](); !(t = (i = a.next()).done); t = !0) {
                var o = i.value;if (this.values[o] !== e.values[o]) return !1;
              }
            } catch (e) {
              n = !0, r = e;
            } finally {
              try {
                !t && a.return && a.return();
              } finally {
                if (n) throw r;
              }
            }return !0;
          } }, { key: "locale", get: function get() {
            return this.loc.locale;
          } }, { key: "numberingSystem", get: function get() {
            return this.loc.numberingSystem;
          } }, { key: "years", get: function get() {
            return this.isValid ? this.values.years || 0 : NaN;
          } }, { key: "months", get: function get() {
            return this.isValid ? this.values.months || 0 : NaN;
          } }, { key: "weeks", get: function get() {
            return this.isValid ? this.values.weeks || 0 : NaN;
          } }, { key: "days", get: function get() {
            return this.isValid ? this.values.days || 0 : NaN;
          } }, { key: "hours", get: function get() {
            return this.isValid ? this.values.hours || 0 : NaN;
          } }, { key: "minutes", get: function get() {
            return this.isValid ? this.values.minutes || 0 : NaN;
          } }, { key: "seconds", get: function get() {
            return this.isValid ? this.values.seconds || 0 : NaN;
          } }, { key: "milliseconds", get: function get() {
            return this.isValid ? this.values.milliseconds || 0 : NaN;
          } }, { key: "isValid", get: function get() {
            return null === this.invalidReason;
          } }, { key: "invalidReason", get: function get() {
            return this.invalid;
          } }], [{ key: "fromMillis", value: function value(t, n) {
            return e.fromObject(Object.assign({ milliseconds: t }, n));
          } }, { key: "fromObject", value: function value(t) {
            return new e({ values: Util.normalizeObject(t, e.normalizeUnit, !0), loc: Locale.fromObject(t), conversionAccuracy: t.conversionAccuracy });
          } }, { key: "fromISO", value: function value(t, n) {
            var r = Object.assign(RegexParser.parseISODuration(t), n);return e.fromObject(r);
          } }, { key: "invalid", value: function value(t) {
            if (!t) throw new InvalidArgumentError("need to specify a reason the DateTime is invalid");if (Settings.throwOnInvalid) throw new InvalidDurationError(t);return new e({ invalidReason: t });
          } }, { key: "normalizeUnit", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] && arguments[1],
                n = { year: "years", years: "years", month: "months", months: "months", week: "weeks", weeks: "weeks", day: "days", days: "days", hour: "hours", hours: "hours", minute: "minutes", minutes: "minutes", second: "seconds", seconds: "seconds", millisecond: "milliseconds", milliseconds: "milliseconds" }[e ? e.toLowerCase() : e];if (!t && !n) throw new InvalidUnitError(e);return n;
          } }]), e;
      }(),
          INVALID$2 = "Invalid Interval";function validateStartEnd(e, t) {
        return !!e && !!t && e.isValid && t.isValid && e <= t;
      }var Interval = function () {
        function e(t) {
          classCallCheck(this, e), this.s = t.start, this.e = t.end, this.invalid = t.invalidReason || null;
        }return createClass(e, [{ key: "length", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : "milliseconds";return this.isValid ? this.toDuration.apply(this, [e]).get(e) : NaN;
          } }, { key: "count", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : "milliseconds";if (!this.isValid) return NaN;var t = this.start.startOf(e),
                n = this.end.startOf(e);return Math.floor(n.diff(t, e).get(e)) + 1;
          } }, { key: "hasSame", value: function value(e) {
            return !!this.isValid && this.e.minus(1).hasSame(this.s, e);
          } }, { key: "isEmpty", value: function value() {
            return this.s.valueOf() === this.e.valueOf();
          } }, { key: "isAfter", value: function value(e) {
            return !!this.isValid && this.s > e;
          } }, { key: "isBefore", value: function value(e) {
            return !!this.isValid && this.e.plus(1) < e;
          } }, { key: "contains", value: function value(e) {
            return !!this.isValid && this.s <= e && this.e > e;
          } }, { key: "set", value: function value() {
            var t = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {},
                n = t.start,
                r = t.end;return this.isValid ? e.fromDateTimes(n || this.s, r || this.e) : this;
          } }, { key: "splitAt", value: function value() {
            if (!this.isValid) return [];for (var t = arguments.length, n = Array(t), r = 0; r < t; r++) {
              n[r] = arguments[r];
            }for (var i = n.map(Util.friendlyDateTime).sort(), a = [], o = this.s, s = 0; o < this.e;) {
              var u = i[s] || this.e,
                  l = +u > +this.e ? this.e : u;a.push(e.fromDateTimes(o, l)), o = l, s += 1;
            }return a;
          } }, { key: "splitBy", value: function value(t) {
            if (!this.isValid) return [];for (var n = Util.friendlyDuration(t), r = [], i = this.s, a = void 0, o = void 0; i < this.e;) {
              o = +(a = i.plus(n)) > +this.e ? this.e : a, r.push(e.fromDateTimes(i, o)), i = o;
            }return r;
          } }, { key: "divideEqually", value: function value(e) {
            return this.isValid ? this.splitBy(this.length() / e).slice(0, e) : [];
          } }, { key: "overlaps", value: function value(e) {
            return this.e > e.s && this.s < e.e;
          } }, { key: "abutsStart", value: function value(e) {
            return !!this.isValid && +this.e == +e.s;
          } }, { key: "abutsEnd", value: function value(e) {
            return !!this.isValid && +e.e == +this.s;
          } }, { key: "engulfs", value: function value(e) {
            return !!this.isValid && this.s <= e.s && this.e >= e.e;
          } }, { key: "equals", value: function value(e) {
            return this.s.equals(e.s) && this.e.equals(e.e);
          } }, { key: "intersection", value: function value(t) {
            if (!this.isValid) return this;var n = this.s > t.s ? this.s : t.s,
                r = this.e < t.e ? this.e : t.e;return n > r ? null : e.fromDateTimes(n, r);
          } }, { key: "union", value: function value(t) {
            if (!this.isValid) return this;var n = this.s < t.s ? this.s : t.s,
                r = this.e > t.e ? this.e : t.e;return e.fromDateTimes(n, r);
          } }, { key: "difference", value: function value() {
            for (var t = this, n = arguments.length, r = Array(n), i = 0; i < n; i++) {
              r[i] = arguments[i];
            }return e.xor([this].concat(r)).map(function (e) {
              return t.intersection(e);
            }).filter(function (e) {
              return e && !e.isEmpty();
            });
          } }, { key: "toString", value: function value() {
            return this.isValid ? "[" + this.s.toISO() + " – " + this.e.toISO() + ")" : INVALID$2;
          } }, { key: "inspect", value: function value() {
            return this.isValid ? "Interval {\n  start: " + this.start.toISO() + ",\n  end: " + this.end.toISO() + ",\n  zone:   " + this.start.zone.name + ",\n  locale:   " + this.start.locale + " }" : "Interval { Invalid, reason: " + this.invalidReason + " }";
          } }, { key: "toISO", value: function value(e) {
            return this.isValid ? this.s.toISO(e) + "/" + this.e.toISO(e) : INVALID$2;
          } }, { key: "toFormat", value: function value(e) {
            var t = (arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {}).separator,
                n = void 0 === t ? " – " : t;return this.isValid ? "" + this.s.toFormat(e) + n + this.e.toFormat(e) : INVALID$2;
          } }, { key: "toDuration", value: function value(e, t) {
            return this.isValid ? this.e.diff(this.s, e, t) : Duration.invalid(this.invalidReason);
          } }, { key: "start", get: function get() {
            return this.isValid ? this.s : null;
          } }, { key: "end", get: function get() {
            return this.isValid ? this.e : null;
          } }, { key: "isValid", get: function get() {
            return null === this.invalidReason;
          } }, { key: "invalidReason", get: function get() {
            return this.invalid;
          } }], [{ key: "invalid", value: function value(t) {
            if (!t) throw new InvalidArgumentError("need to specify a reason the DateTime is invalid");if (Settings.throwOnInvalid) throw new InvalidIntervalError(t);return new e({ invalidReason: t });
          } }, { key: "fromDateTimes", value: function value(t, n) {
            var r = Util.friendlyDateTime(t),
                i = Util.friendlyDateTime(n);return new e({ start: r, end: i, invalidReason: validateStartEnd(r, i) ? null : "invalid endpoints" });
          } }, { key: "after", value: function value(t, n) {
            var r = Util.friendlyDuration(n),
                i = Util.friendlyDateTime(t);return e.fromDateTimes(i, i.plus(r));
          } }, { key: "before", value: function value(t, n) {
            var r = Util.friendlyDuration(n),
                i = Util.friendlyDateTime(t);return e.fromDateTimes(i.minus(r), i);
          } }, { key: "fromISO", value: function value(t, n) {
            if (t) {
              var r = t.split(/\//),
                  i = slicedToArray(r, 2),
                  a = i[0],
                  o = i[1];if (a && o) return e.fromDateTimes(DateTime.fromISO(a, n), DateTime.fromISO(o, n));
            }return e.invalid("invalid ISO format");
          } }, { key: "merge", value: function value(e) {
            var t = e.sort(function (e, t) {
              return e.s - t.s;
            }).reduce(function (e, t) {
              var n = slicedToArray(e, 2),
                  r = n[0],
                  i = n[1];return i ? i.overlaps(t) || i.abutsStart(t) ? [r, i.union(t)] : [r.concat([i]), t] : [r, t];
            }, [[], null]),
                n = slicedToArray(t, 2),
                r = n[0],
                i = n[1];return i && r.push(i), r;
          } }, { key: "xor", value: function value(t) {
            var n,
                r = null,
                i = 0,
                a = [],
                o = t.map(function (e) {
              return [{ time: e.s, type: "s" }, { time: e.e, type: "e" }];
            }),
                s = (n = Array.prototype).concat.apply(n, toConsumableArray(o)).sort(function (e, t) {
              return e.time - t.time;
            }),
                u = !0,
                l = !1,
                c = void 0;try {
              for (var d, f = s[Symbol.iterator](); !(u = (d = f.next()).done); u = !0) {
                var m = d.value;1 === (i += "s" === m.type ? 1 : -1) ? r = m.time : (r && +r != +m.time && a.push(e.fromDateTimes(r, m.time)), r = null);
              }
            } catch (e) {
              l = !0, c = e;
            } finally {
              try {
                !u && f.return && f.return();
              } finally {
                if (l) throw c;
              }
            }return e.merge(a);
          } }]), e;
      }(),
          Info = function () {
        function e() {
          classCallCheck(this, e);
        }return createClass(e, null, [{ key: "hasDST", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : Settings.defaultZone,
                t = DateTime.local().setZone(e).set({ month: 12 });return !e.universal && t.offset !== t.set({ month: 6 }).offset;
          } }, { key: "months", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : "long",
                t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {},
                n = t.locale,
                r = void 0 === n ? null : n,
                i = t.numberingSystem,
                a = void 0 === i ? null : i,
                o = t.outputCalendar,
                s = void 0 === o ? "gregory" : o;return Locale.create(r, a, s).months(e);
          } }, { key: "monthsFormat", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : "long",
                t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {},
                n = t.locale,
                r = void 0 === n ? null : n,
                i = t.numberingSystem,
                a = void 0 === i ? null : i,
                o = t.outputCalendar,
                s = void 0 === o ? "gregory" : o;return Locale.create(r, a, s).months(e, !0);
          } }, { key: "weekdays", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : "long",
                t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {},
                n = t.locale,
                r = void 0 === n ? null : n,
                i = t.numberingSystem,
                a = void 0 === i ? null : i;return Locale.create(r, a, null).weekdays(e);
          } }, { key: "weekdaysFormat", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : "long",
                t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {},
                n = t.locale,
                r = void 0 === n ? null : n,
                i = t.numberingSystem,
                a = void 0 === i ? null : i;return Locale.create(r, a, null).weekdays(e, !0);
          } }, { key: "meridiems", value: function value() {
            var e = (arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {}).locale,
                t = void 0 === e ? null : e;return Locale.create(t).meridiems();
          } }, { key: "eras", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : "short",
                t = (arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {}).locale,
                n = void 0 === t ? null : t;return Locale.create(n, null, "gregory").eras(e);
          } }, { key: "features", value: function value() {
            var e = !1,
                t = !1,
                n = !1;if (Util.hasIntl()) {
              e = !0, t = Util.hasFormatToParts();try {
                n = "America/New_York" === new Intl.DateTimeFormat("en", { timeZone: "America/New_York" }).resolvedOptions().timeZone;
              } catch (e) {
                n = !1;
              }
            }return { intl: e, intlTokens: t, zones: n };
          } }]), e;
      }(),
          MISSING_FTP = "missing Intl.DateTimeFormat.formatToParts support";function intUnit(e) {
        var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : function (e) {
          return e;
        };return { regex: e, deser: function deser(e) {
            var n = slicedToArray(e, 1)[0];return t(parseInt(n));
          } };
      }function fixListRegex(e) {
        return e.replace(/\./, "\\.?");
      }function stripInsensitivities(e) {
        return e.replace(/\./, "").toLowerCase();
      }function oneOf(e, t) {
        return null === e ? null : { regex: RegExp(e.map(fixListRegex).join("|")), deser: function deser(n) {
            var r = slicedToArray(n, 1)[0];return e.findIndex(function (e) {
              return stripInsensitivities(r) === stripInsensitivities(e);
            }) + t;
          } };
      }function offset(e, t) {
        return { regex: e, deser: function deser(e) {
            var t = slicedToArray(e, 3),
                n = t[1],
                r = t[2];return Util.signedOffset(n, r);
          }, groups: t };
      }function simple(e) {
        return { regex: e, deser: function deser(e) {
            return slicedToArray(e, 1)[0];
          } };
      }function unitForToken(e, t) {
        var n = /\d/,
            r = /\d{2}/,
            i = /\d{3}/,
            a = /\d{4}/,
            o = /\d{1,2}/,
            s = /\d{1,3}/,
            u = /\d{2,4}/,
            l = function l(e) {
          return { regex: RegExp(e.val), deser: function deser(e) {
              return slicedToArray(e, 1)[0];
            }, literal: !0 };
        },
            c = function (c) {
          if (e.literal) return l(c);switch (c.val) {case "G":
              return oneOf(t.eras("short", !1), 0);case "GG":
              return oneOf(t.eras("long", !1), 0);case "y":
              return intUnit(/\d{1,6}/);case "yy":
              return intUnit(u, Util.untruncateYear);case "yyyy":
              return intUnit(a);case "yyyyy":
              return intUnit(/\d{4,6}/);case "yyyyyy":
              return intUnit(/\d{6}/);case "M":
              return intUnit(o);case "MM":
              return intUnit(r);case "MMM":
              return oneOf(t.months("short", !1, !1), 1);case "MMMM":
              return oneOf(t.months("long", !1, !1), 1);case "L":
              return intUnit(o);case "LL":
              return intUnit(r);case "LLL":
              return oneOf(t.months("short", !0, !1), 1);case "LLLL":
              return oneOf(t.months("long", !0, !1), 1);case "d":
              return intUnit(o);case "dd":
              return intUnit(r);case "o":
              return intUnit(s);case "ooo":
              return intUnit(i);case "HH":
              return intUnit(r);case "H":
              return intUnit(o);case "hh":
              return intUnit(r);case "h":
              return intUnit(o);case "mm":
              return intUnit(r);case "m":case "s":
              return intUnit(o);case "ss":
              return intUnit(r);case "S":
              return intUnit(s);case "SSS":
              return intUnit(i);case "u":
              return simple(/\d{1,9}/);case "a":
              return oneOf(t.meridiems(), 0);case "kkkk":
              return intUnit(a);case "kk":
              return intUnit(u, Util.untruncateYear);case "W":
              return intUnit(o);case "WW":
              return intUnit(r);case "E":case "c":
              return intUnit(n);case "EEE":
              return oneOf(t.weekdays("short", !1, !1), 1);case "EEEE":
              return oneOf(t.weekdays("long", !1, !1), 1);case "ccc":
              return oneOf(t.weekdays("short", !0, !1), 1);case "cccc":
              return oneOf(t.weekdays("long", !0, !1), 1);case "Z":case "ZZ":
              return offset(/([+-]\d{1,2})(?::(\d{2}))?/, 2);case "ZZZ":
              return offset(/([+-]\d{1,2})(\d{2})?/, 2);case "z":
              return simple(/[A-Za-z_]{1,256}\/[A-Za-z_]{1,256}/);default:
              return l(c);}
        }(e) || { invalidReason: MISSING_FTP };return c.token = e, c;
      }function buildRegex(e) {
        return ["^" + e.map(function (e) {
          return e.regex;
        }).reduce(function (e, t) {
          return e + "(" + t.source + ")";
        }, "") + "$", e];
      }function match(e, t, n) {
        var r = e.match(t);if (r) {
          var i = {},
              a = 1;for (var o in n) {
            if (n.hasOwnProperty(o)) {
              var s = n[o],
                  u = s.groups ? s.groups + 1 : 1;!s.literal && s.token && (i[s.token.val[0]] = s.deser(r.slice(a, a + u))), a += u;
            }
          }return [r, i];
        }return [r, {}];
      }function dateTimeFromMatches(e) {
        var t = void 0;t = Util.isUndefined(e.Z) ? Util.isUndefined(e.z) ? null : new IANAZone(e.z) : new FixedOffsetZone(e.Z), Util.isUndefined(e.h) || (e.h < 12 && 1 === e.a ? e.h += 12 : 12 === e.h && 0 === e.a && (e.h = 0)), 0 === e.G && e.y && (e.y = -e.y), Util.isUndefined(e.u) || (e.S = Util.parseMillis(e.u));return [Object.keys(e).reduce(function (t, n) {
          var r = function (e) {
            switch (e) {case "S":
                return "millisecond";case "s":
                return "second";case "m":
                return "minute";case "h":case "H":
                return "hour";case "d":
                return "day";case "o":
                return "ordinal";case "L":case "M":
                return "month";case "y":
                return "year";case "E":case "c":
                return "weekday";case "W":
                return "weekNumber";case "k":
                return "weekYear";default:
                return null;}
          }(n);return r && (t[r] = e[n]), t;
        }, {}), t];
      }var TokenParser = function () {
        function e(t) {
          classCallCheck(this, e), this.loc = t;
        }return createClass(e, [{ key: "explainParse", value: function value(e, t) {
            var n = this,
                r = Formatter.parseFormat(t),
                i = r.map(function (e) {
              return unitForToken(e, n.loc);
            }),
                a = i.find(function (e) {
              return e.invalidReason;
            });if (a) return { input: e, tokens: r, invalidReason: a.invalidReason };var o = buildRegex(i),
                s = slicedToArray(o, 2),
                u = s[0],
                l = s[1],
                c = RegExp(u, "i"),
                d = match(e, c, l),
                f = slicedToArray(d, 2),
                m = f[0],
                h = f[1],
                y = h ? dateTimeFromMatches(h) : [null, null],
                v = slicedToArray(y, 2);return { input: e, tokens: r, regex: c, rawMatches: m, matches: h, result: v[0], zone: v[1] };
          } }, { key: "parseDateTime", value: function value(e, t) {
            var n = this.explainParse(e, t);return [n.result, n.zone, n.invalidReason];
          } }]), e;
      }(),
          nonLeapLadder = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334],
          leapLadder = [0, 31, 60, 91, 121, 152, 182, 213, 244, 274, 305, 335];function dayOfWeek(e, t, n) {
        var r = new Date(Date.UTC(e, t - 1, n)).getUTCDay();return 0 === r ? 7 : r;
      }function lastWeekNumber(e) {
        var t = (e + Math.floor(e / 4) - Math.floor(e / 100) + Math.floor(e / 400)) % 7,
            n = e - 1,
            r = (n + Math.floor(n / 4) - Math.floor(n / 100) + Math.floor(n / 400)) % 7;return 4 === t || 3 === r ? 53 : 52;
      }function computeOrdinal(e, t, n) {
        return n + (Util.isLeapYear(e) ? leapLadder : nonLeapLadder)[t - 1];
      }function uncomputeOrdinal(e, t) {
        var n = Util.isLeapYear(e) ? leapLadder : nonLeapLadder,
            r = n.findIndex(function (e) {
          return e < t;
        });return { month: r + 1, day: t - n[r] };
      }var Conversions = function () {
        function e() {
          classCallCheck(this, e);
        }return createClass(e, null, [{ key: "gregorianToWeek", value: function value(e) {
            var t = e.year,
                n = e.month,
                r = e.day,
                i = computeOrdinal(t, n, r),
                a = dayOfWeek(t, n, r),
                o = Math.floor((i - a + 10) / 7),
                s = void 0;return o < 1 ? o = lastWeekNumber(s = t - 1) : o > lastWeekNumber(t) ? (s = t + 1, o = 1) : s = t, Object.assign({ weekYear: s, weekNumber: o, weekday: a }, Util.timeObject(e));
          } }, { key: "weekToGregorian", value: function value(e) {
            var t = e.weekYear,
                n = e.weekNumber,
                r = e.weekday,
                i = dayOfWeek(t, 1, 4),
                a = Util.daysInYear(t),
                o = 7 * n + r - i - 3,
                s = void 0;o < 1 ? (s = t - 1, o += Util.daysInYear(s)) : o > a ? (s = t + 1, o -= Util.daysInYear(s)) : s = t;var u = uncomputeOrdinal(s, o),
                l = u.month,
                c = u.day;return Object.assign({ year: s, month: l, day: c }, Util.timeObject(e));
          } }, { key: "gregorianToOrdinal", value: function value(e) {
            var t = e.year,
                n = computeOrdinal(t, e.month, e.day);return Object.assign({ year: t, ordinal: n }, Util.timeObject(e));
          } }, { key: "ordinalToGregorian", value: function value(e) {
            var t = e.year,
                n = uncomputeOrdinal(t, e.ordinal),
                r = n.month,
                i = n.day;return Object.assign({ year: t, month: r, day: i }, Util.timeObject(e));
          } }, { key: "hasInvalidWeekData", value: function value(e) {
            var t = Util.isNumber(e.weekYear),
                n = Util.numberBetween(e.weekNumber, 1, lastWeekNumber(e.weekYear)),
                r = Util.numberBetween(e.weekday, 1, 7);return t ? n ? !r && "weekday out of range" : "week out of range" : "weekYear out of range";
          } }, { key: "hasInvalidOrdinalData", value: function value(e) {
            var t = Util.isNumber(e.year),
                n = Util.numberBetween(e.ordinal, 1, Util.daysInYear(e.year));return t ? !n && "ordinal out of range" : "year out of range";
          } }, { key: "hasInvalidGregorianData", value: function value(e) {
            var t = Util.isNumber(e.year),
                n = Util.numberBetween(e.month, 1, 12),
                r = Util.numberBetween(e.day, 1, Util.daysInMonth(e.year, e.month));return t ? n ? !r && "day out of range" : "month out of range" : "year out of range";
          } }, { key: "hasInvalidTimeData", value: function value(e) {
            var t = Util.numberBetween(e.hour, 0, 23),
                n = Util.numberBetween(e.minute, 0, 59),
                r = Util.numberBetween(e.second, 0, 59),
                i = Util.numberBetween(e.millisecond, 0, 999);return t ? n ? r ? !i && "millisecond out of range" : "second out of range" : "minute out of range" : "hour out of range";
          } }]), e;
      }(),
          INVALID = "Invalid DateTime",
          INVALID_INPUT = "invalid input",
          UNSUPPORTED_ZONE = "unsupported zone",
          UNPARSABLE = "unparsable";function possiblyCachedWeekData(e) {
        return null === e.weekData && (e.weekData = Conversions.gregorianToWeek(e.c)), e.weekData;
      }function clone(e, t) {
        var n = { ts: e.ts, zone: e.zone, c: e.c, o: e.o, loc: e.loc, invalidReason: e.invalidReason };return new DateTime(Object.assign({}, n, t, { old: n }));
      }function fixOffset(e, t, n) {
        var r = e - 60 * t * 1e3,
            i = n.offset(r);if (t === i) return [r, t];r -= 60 * (i - t) * 1e3;var a = n.offset(r);return i === a ? [r, i] : [e - 60 * Math.min(i, a) * 1e3, Math.max(i, a)];
      }function tsToObj(e, t) {
        var n = new Date(e += 60 * t * 1e3);return { year: n.getUTCFullYear(), month: n.getUTCMonth() + 1, day: n.getUTCDate(), hour: n.getUTCHours(), minute: n.getUTCMinutes(), second: n.getUTCSeconds(), millisecond: n.getUTCMilliseconds() };
      }function objToLocalTS(e) {
        var t = Date.UTC(e.year, e.month - 1, e.day, e.hour, e.minute, e.second, e.millisecond);return e.year < 100 && e.year >= 0 && (t = new Date(t)).setUTCFullYear(e.year), +t;
      }function objToTS(e, t, n) {
        return fixOffset(objToLocalTS(e), t, n);
      }function adjustTime(e, t) {
        var n = e.o,
            r = Object.assign({}, e.c, { year: e.c.year + t.years, month: e.c.month + t.months, day: e.c.day + t.days + 7 * t.weeks }),
            i = Duration.fromObject({ hours: t.hours, minutes: t.minutes, seconds: t.seconds, milliseconds: t.milliseconds }).as("milliseconds"),
            a = fixOffset(objToLocalTS(r), n, e.zone),
            o = slicedToArray(a, 2),
            s = o[0],
            u = o[1];return 0 !== i && (s += i, u = e.zone.offset(s)), { ts: s, o: u };
      }function parseDataToDateTime(e, t, n) {
        var r = n.setZone,
            i = n.zone;if (e && 0 !== Object.keys(e).length) {
          var a = t || i,
              o = DateTime.fromObject(Object.assign(e, n, { zone: a }));return r ? o : o.setZone(i);
        }return DateTime.invalid(UNPARSABLE);
      }function toTechFormat(e, t) {
        return e.isValid ? Formatter.create(Locale.create("en-US")).formatDateTimeFromString(e, t) : null;
      }function toTechTimeFormat(e, t) {
        var n = t.suppressSeconds,
            r = void 0 !== n && n,
            i = t.suppressMilliseconds,
            a = void 0 !== i && i,
            o = t.includeOffset,
            s = void 0 === o || o,
            u = t.includeZone,
            l = void 0 !== u && u,
            c = t.spaceZone,
            d = void 0 !== c && c,
            f = "HH:mm";return r && 0 === e.second && 0 === e.millisecond || (f += ":ss", a && 0 === e.millisecond || (f += ".SSS")), (l || s) && d && (f += " "), l ? f += "z" : s && (f += "ZZ"), toTechFormat(e, f);
      }var defaultUnitValues = { month: 1, day: 1, hour: 0, minute: 0, second: 0, millisecond: 0 },
          defaultWeekUnitValues = { weekNumber: 1, weekday: 1, hour: 0, minute: 0, second: 0, millisecond: 0 },
          defaultOrdinalUnitValues = { ordinal: 1, hour: 0, minute: 0, second: 0, millisecond: 0 },
          orderedUnits = ["year", "month", "day", "hour", "minute", "second", "millisecond"],
          orderedWeekUnits = ["weekYear", "weekNumber", "weekday", "hour", "minute", "second", "millisecond"],
          orderedOrdinalUnits = ["year", "ordinal", "hour", "minute", "second", "millisecond"];function normalizeUnit(e) {
        var t = arguments.length > 1 && void 0 !== arguments[1] && arguments[1],
            n = { year: "year", years: "year", month: "month", months: "month", day: "day", days: "day", hour: "hour", hours: "hour", minute: "minute", minutes: "minute", second: "second", seconds: "second", millisecond: "millisecond", milliseconds: "millisecond", weekday: "weekday", weekdays: "weekday", weeknumber: "weekNumber", weeksnumber: "weekNumber", weeknumbers: "weekNumber", weekyear: "weekYear", weekyears: "weekYear", ordinal: "ordinal" }[e ? e.toLowerCase() : e];if (!t && !n) throw new InvalidUnitError(e);return n;
      }function quickDT(e, t) {
        var n = !0,
            r = !1,
            i = void 0;try {
          for (var a, o = orderedUnits[Symbol.iterator](); !(n = (a = o.next()).done); n = !0) {
            var s = a.value;Util.isUndefined(e[s]) && (e[s] = defaultUnitValues[s]);
          }
        } catch (e) {
          r = !0, i = e;
        } finally {
          try {
            !n && o.return && o.return();
          } finally {
            if (r) throw i;
          }
        }var u = Conversions.hasInvalidGregorianData(e) || Conversions.hasInvalidTimeData(e);if (u) return DateTime.invalid(u);var l = Settings.now(),
            c = objToTS(e, t.offset(l), t),
            d = slicedToArray(c, 2),
            f = d[0],
            m = d[1];return new DateTime({ ts: f, zone: t, o: m });
      }var DateTime = function () {
        function e(t) {
          classCallCheck(this, e);var n = t.zone || Settings.defaultZone,
              r = t.invalidReason || (Number.isNaN(t.ts) ? INVALID_INPUT : null) || (n.isValid ? null : UNSUPPORTED_ZONE);this.ts = Util.isUndefined(t.ts) ? Settings.now() : t.ts;var i = null,
              a = null;if (!r) {
            var o = t.old && t.old.ts === this.ts && t.old.zone.equals(n);i = o ? t.old.c : tsToObj(this.ts, n.offset(this.ts)), a = o ? t.old.o : n.offset(this.ts);
          }this.zone = n, this.loc = t.loc || Locale.create(), this.invalid = r, this.weekData = null, this.c = i, this.o = a;
        }return createClass(e, [{ key: "get", value: function value(e) {
            return this[e];
          } }, { key: "resolvedLocaleOpts", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {},
                t = Formatter.create(this.loc.clone(e), e).resolvedOptions(this);return { locale: t.locale, numberingSystem: t.numberingSystem, outputCalendar: t.calendar };
          } }, { key: "toUTC", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : 0,
                t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return this.setZone(FixedOffsetZone.instance(e), t);
          } }, { key: "toLocal", value: function value() {
            return this.setZone(new LocalZone());
          } }, { key: "setZone", value: function value(t) {
            var n = (arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {}).keepCalendarTime,
                r = void 0 !== n && n;if ((t = Util.normalizeZone(t)).equals(this.zone)) return this;if (t.isValid) {
              return clone(this, { ts: r ? this.ts + 60 * (this.o - t.offset(this.ts)) * 1e3 : this.ts, zone: t });
            }return e.invalid(UNSUPPORTED_ZONE);
          } }, { key: "reconfigure", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {},
                t = e.locale,
                n = e.numberingSystem,
                r = e.outputCalendar;return clone(this, { loc: this.loc.clone({ locale: t, numberingSystem: n, outputCalendar: r }) });
          } }, { key: "setLocale", value: function value(e) {
            return this.reconfigure({ locale: e });
          } }, { key: "set", value: function value(e) {
            if (!this.isValid) return this;var t = Util.normalizeObject(e, normalizeUnit),
                n = void 0;!Util.isUndefined(t.weekYear) || !Util.isUndefined(t.weekNumber) || !Util.isUndefined(t.weekday) ? n = Conversions.weekToGregorian(Object.assign(Conversions.gregorianToWeek(this.c), t)) : Util.isUndefined(t.ordinal) ? (n = Object.assign(this.toObject(), t), Util.isUndefined(t.day) && (n.day = Math.min(Util.daysInMonth(n.year, n.month), n.day))) : n = Conversions.ordinalToGregorian(Object.assign(Conversions.gregorianToOrdinal(this.c), t));var r = objToTS(n, this.o, this.zone),
                i = slicedToArray(r, 2);return clone(this, { ts: i[0], o: i[1] });
          } }, { key: "plus", value: function value(e) {
            if (!this.isValid) return this;return clone(this, adjustTime(this, Util.friendlyDuration(e)));
          } }, { key: "minus", value: function value(e) {
            if (!this.isValid) return this;return clone(this, adjustTime(this, Util.friendlyDuration(e).negate()));
          } }, { key: "startOf", value: function value(e) {
            if (!this.isValid) return this;var t = {},
                n = Duration.normalizeUnit(e);switch (n) {case "years":
                t.month = 1;case "months":
                t.day = 1;case "weeks":case "days":
                t.hour = 0;case "hours":
                t.minute = 0;case "minutes":
                t.second = 0;case "seconds":
                t.millisecond = 0;break;case "milliseconds":
                break;default:
                throw new InvalidUnitError(e);}return "weeks" === n && (t.weekday = 1), this.set(t);
          } }, { key: "endOf", value: function value(e) {
            return this.isValid ? this.startOf(e).plus(defineProperty({}, e, 1)).minus(1) : this;
          } }, { key: "toFormat", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return this.isValid ? Formatter.create(this.loc.redefaultToEN(), t).formatDateTimeFromString(this, e) : INVALID;
          } }, { key: "toLocaleString", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : Formats.DATE_SHORT;return this.isValid ? Formatter.create(this.loc.clone(e), e).formatDateTime(this) : INVALID;
          } }, { key: "toLocaleParts", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {};return this.isValid ? Formatter.create(this.loc.clone(e), e).formatDateTimeParts(this) : [];
          } }, { key: "toISO", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {};return this.isValid ? this.toISODate() + "T" + this.toISOTime(e) : null;
          } }, { key: "toISODate", value: function value() {
            return toTechFormat(this, "yyyy-MM-dd");
          } }, { key: "toISOWeekDate", value: function value() {
            return toTechFormat(this, "kkkk-'W'WW-c");
          } }, { key: "toISOTime", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {},
                t = e.suppressMilliseconds,
                n = void 0 !== t && t,
                r = e.suppressSeconds,
                i = void 0 !== r && r,
                a = e.includeOffset;return toTechTimeFormat(this, { suppressSeconds: i, suppressMilliseconds: n, includeOffset: void 0 === a || a });
          } }, { key: "toRFC2822", value: function value() {
            return toTechFormat(this, "EEE, dd LLL yyyy hh:mm:ss ZZZ");
          } }, { key: "toHTTP", value: function value() {
            return toTechFormat(this.toUTC(), "EEE, dd LLL yyyy HH:mm:ss 'GMT'");
          } }, { key: "toSQLDate", value: function value() {
            return toTechFormat(this, "yyyy-MM-dd");
          } }, { key: "toSQLTime", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {},
                t = e.includeOffset,
                n = void 0 === t || t,
                r = e.includeZone;return toTechTimeFormat(this, { includeOffset: n, includeZone: void 0 !== r && r, spaceZone: !0 });
          } }, { key: "toSQL", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {};return this.isValid ? this.toSQLDate() + " " + this.toSQLTime(e) : null;
          } }, { key: "toString", value: function value() {
            return this.isValid ? this.toISO() : INVALID;
          } }, { key: "inspect", value: function value() {
            return this.isValid ? "DateTime {\n  ts: " + this.toISO() + ",\n  zone: " + this.zone.name + ",\n  locale: " + this.locale + " }" : "DateTime { Invalid, reason: " + this.invalidReason + " }";
          } }, { key: "valueOf", value: function value() {
            return this.isValid ? this.ts : NaN;
          } }, { key: "toJSON", value: function value() {
            return this.toISO();
          } }, { key: "toObject", value: function value() {
            var e = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : {};if (!this.isValid) return {};var t = Object.assign({}, this.c);return e.includeConfig && (t.outputCalendar = this.outputCalendar, t.numberingSystem = this.loc.numberingSystem, t.locale = this.loc.locale), t;
          } }, { key: "toJSDate", value: function value() {
            return new Date(this.isValid ? this.ts : NaN);
          } }, { key: "diff", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : "milliseconds",
                n = arguments.length > 2 && void 0 !== arguments[2] ? arguments[2] : {};if (!this.isValid || !e.isValid) return Duration.invalid(this.invalidReason || e.invalidReason);var r = Util.maybeArray(t).map(Duration.normalizeUnit),
                i = e.valueOf() > this.valueOf(),
                a = i ? e : this,
                o = {},
                s = i ? this : e,
                u = null;if (r.indexOf("years") >= 0) {
              var l = a.year - s.year;(s = s.set({ year: a.year })) > a && (s = s.minus({ years: 1 }), l -= 1), o.years = l, u = "years";
            }if (r.indexOf("months") >= 0) {
              var c = a.year - s.year,
                  d = a.month - s.month + 12 * c;(s = s.set({ year: a.year, month: a.month })) > a && (s = s.minus({ months: 1 }), d -= 1), o.months = d, u = "months";
            }var f = function f() {
              var e = function e(_e2) {
                return _e2.toUTC(0, { keepCalendarTime: !0 }).startOf("day").valueOf();
              },
                  t = e(a) - e(s);return Math.floor(Duration.fromMillis(t, n).shiftTo("days").days);
            };if (r.indexOf("weeks") >= 0) {
              var m = f(),
                  h = (m - m % 7) / 7;(s = s.plus({ weeks: h })) > a && (s = s.minus({ weeks: 1 }), h -= 1), o.weeks = h, u = "weeks";
            }if (r.indexOf("days") >= 0) {
              var y = f();(s = s.set({ year: a.year, month: a.month, day: a.day })) > a && (s = s.minus({ days: 1 }), y -= 1), o.days = y, u = "days";
            }var v = Duration.fromMillis(a - s, n),
                g = r.filter(function (e) {
              return ["hours", "minutes", "seconds", "milliseconds"].indexOf(e) >= 0;
            }),
                T = g.length > 0 ? g : [u],
                k = v.shiftTo.apply(v, toConsumableArray(T)).plus(Duration.fromObject(Object.assign(o, n)));return i ? k.negate() : k;
          } }, { key: "diffNow", value: function value() {
            var t = arguments.length > 0 && void 0 !== arguments[0] ? arguments[0] : "milliseconds",
                n = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return this.diff(e.local(), t, n);
          } }, { key: "until", value: function value(e) {
            return this.isValid ? Interval.fromDateTimes(this, e) : this;
          } }, { key: "hasSame", value: function value(e, t) {
            if (!this.isValid) return !1;if ("millisecond" === t) return this.valueOf() === e.valueOf();var n = e.valueOf();return this.startOf(t) <= n && n <= this.endOf(t);
          } }, { key: "equals", value: function value(e) {
            return !(!this.isValid || !e.isValid) && this.valueOf() === e.valueOf() && this.zone.equals(e.zone) && this.loc.equals(e.loc);
          } }, { key: "isValid", get: function get() {
            return null === this.invalidReason;
          } }, { key: "invalidReason", get: function get() {
            return this.invalid;
          } }, { key: "locale", get: function get() {
            return this.loc.locale;
          } }, { key: "numberingSystem", get: function get() {
            return this.loc.numberingSystem;
          } }, { key: "outputCalendar", get: function get() {
            return this.loc.outputCalendar;
          } }, { key: "zoneName", get: function get() {
            return this.zone.name;
          } }, { key: "year", get: function get() {
            return this.isValid ? this.c.year : NaN;
          } }, { key: "month", get: function get() {
            return this.isValid ? this.c.month : NaN;
          } }, { key: "day", get: function get() {
            return this.isValid ? this.c.day : NaN;
          } }, { key: "hour", get: function get() {
            return this.isValid ? this.c.hour : NaN;
          } }, { key: "minute", get: function get() {
            return this.isValid ? this.c.minute : NaN;
          } }, { key: "second", get: function get() {
            return this.isValid ? this.c.second : NaN;
          } }, { key: "millisecond", get: function get() {
            return this.isValid ? this.c.millisecond : NaN;
          } }, { key: "weekYear", get: function get() {
            return this.isValid ? possiblyCachedWeekData(this).weekYear : NaN;
          } }, { key: "weekNumber", get: function get() {
            return this.isValid ? possiblyCachedWeekData(this).weekNumber : NaN;
          } }, { key: "weekday", get: function get() {
            return this.isValid ? possiblyCachedWeekData(this).weekday : NaN;
          } }, { key: "ordinal", get: function get() {
            return this.isValid ? Conversions.gregorianToOrdinal(this.c).ordinal : NaN;
          } }, { key: "monthShort", get: function get() {
            return this.isValid ? Info.months("short", { locale: this.locale })[this.month - 1] : null;
          } }, { key: "monthLong", get: function get() {
            return this.isValid ? Info.months("long", { locale: this.locale })[this.month - 1] : null;
          } }, { key: "weekdayShort", get: function get() {
            return this.isValid ? Info.weekdays("short", { locale: this.locale })[this.weekday - 1] : null;
          } }, { key: "weekdayLong", get: function get() {
            return this.isValid ? Info.weekdays("long", { locale: this.locale })[this.weekday - 1] : null;
          } }, { key: "offset", get: function get() {
            return this.isValid ? this.zone.offset(this.ts) : NaN;
          } }, { key: "offsetNameShort", get: function get() {
            return this.isValid ? this.zone.offsetName(this.ts, { format: "short", locale: this.locale }) : null;
          } }, { key: "offsetNameLong", get: function get() {
            return this.isValid ? this.zone.offsetName(this.ts, { format: "long", locale: this.locale }) : null;
          } }, { key: "isOffsetFixed", get: function get() {
            return this.zone.universal;
          } }, { key: "isInDST", get: function get() {
            return !this.isOffsetFixed && (this.offset > this.set({ month: 1 }).offset || this.offset > this.set({ month: 5 }).offset);
          } }, { key: "isInLeapYear", get: function get() {
            return Util.isLeapYear(this.year);
          } }, { key: "daysInMonth", get: function get() {
            return Util.daysInMonth(this.year, this.month);
          } }, { key: "daysInYear", get: function get() {
            return this.isValid ? Util.daysInYear(this.year) : NaN;
          } }], [{ key: "local", value: function value(t, n, r, i, a, o, s) {
            return Util.isUndefined(t) ? new e({ ts: Settings.now() }) : quickDT({ year: t, month: n, day: r, hour: i, minute: a, second: o, millisecond: s }, Settings.defaultZone);
          } }, { key: "utc", value: function value(t, n, r, i, a, o, s) {
            return Util.isUndefined(t) ? new e({ ts: Settings.now(), zone: FixedOffsetZone.utcInstance }) : quickDT({ year: t, month: n, day: r, hour: i, minute: a, second: o, millisecond: s }, FixedOffsetZone.utcInstance);
          } }, { key: "fromJSDate", value: function value(t) {
            var n = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return new e({ ts: Util.isDate(t) ? t.valueOf() : NaN, zone: Util.normalizeZone(n.zone), loc: Locale.fromObject(n) });
          } }, { key: "fromMillis", value: function value(t) {
            var n = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {};return new e({ ts: t, zone: Util.normalizeZone(n.zone), loc: Locale.fromObject(n) });
          } }, { key: "fromObject", value: function value(t) {
            var n = Util.normalizeZone(t.zone);if (!n.isValid) return e.invalid(UNSUPPORTED_ZONE);var r = Settings.now(),
                i = n.offset(r),
                a = Util.normalizeObject(t, normalizeUnit, !0),
                o = !Util.isUndefined(a.ordinal),
                s = !Util.isUndefined(a.year),
                u = !Util.isUndefined(a.month) || !Util.isUndefined(a.day),
                l = s || u,
                c = a.weekYear || a.weekNumber,
                d = Locale.fromObject(t);if ((l || o) && c) throw new ConflictingSpecificationError("Can't mix weekYear/weekNumber units with year/month/day or ordinals");if (u && o) throw new ConflictingSpecificationError("Can't mix ordinal dates with month/day");var f = c || a.weekday && !l,
                m = void 0,
                h = void 0,
                y = tsToObj(r, i);f ? (m = orderedWeekUnits, h = defaultWeekUnitValues, y = Conversions.gregorianToWeek(y)) : o ? (m = orderedOrdinalUnits, h = defaultOrdinalUnitValues, y = Conversions.gregorianToOrdinal(y)) : (m = orderedUnits, h = defaultUnitValues);var v = !1,
                g = !0,
                T = !1,
                k = void 0;try {
              for (var p, O = m[Symbol.iterator](); !(g = (p = O.next()).done); g = !0) {
                var I = p.value,
                    S = a[I];Util.isUndefined(S) ? a[I] = v ? h[I] : y[I] : v = !0;
              }
            } catch (e) {
              T = !0, k = e;
            } finally {
              try {
                !g && O.return && O.return();
              } finally {
                if (T) throw k;
              }
            }var E = (f ? Conversions.hasInvalidWeekData(a) : o ? Conversions.hasInvalidOrdinalData(a) : Conversions.hasInvalidGregorianData(a)) || Conversions.hasInvalidTimeData(a);if (E) return e.invalid(E);var D = objToTS(f ? Conversions.weekToGregorian(a) : o ? Conversions.ordinalToGregorian(a) : a, i, n),
                w = slicedToArray(D, 2),
                b = new e({ ts: w[0], zone: n, o: w[1], loc: d });return a.weekday && l && t.weekday !== b.weekday ? e.invalid("mismatched weekday") : b;
          } }, { key: "fromISO", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {},
                n = RegexParser.parseISODate(e),
                r = slicedToArray(n, 2);return parseDataToDateTime(r[0], r[1], t);
          } }, { key: "fromRFC2822", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {},
                n = RegexParser.parseRFC2822Date(e),
                r = slicedToArray(n, 2);return parseDataToDateTime(r[0], r[1], t);
          } }, { key: "fromHTTP", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {},
                n = RegexParser.parseHTTPDate(e),
                r = slicedToArray(n, 2);return parseDataToDateTime(r[0], r[1], t);
          } }, { key: "fromString", value: function value(t, n) {
            var r = arguments.length > 2 && void 0 !== arguments[2] ? arguments[2] : {};if (Util.isUndefined(t) || Util.isUndefined(n)) throw new InvalidArgumentError("fromString requires an input string and a format");var i = r.locale,
                a = void 0 === i ? null : i,
                o = r.numberingSystem,
                s = void 0 === o ? null : o,
                u = new TokenParser(Locale.fromOpts({ locale: a, numberingSystem: s, defaultToEN: !0 })).parseDateTime(t, n),
                l = slicedToArray(u, 3),
                c = l[0],
                d = l[1],
                f = l[2];return f ? e.invalid(f) : parseDataToDateTime(c, d, r);
          } }, { key: "fromSQL", value: function value(e) {
            var t = arguments.length > 1 && void 0 !== arguments[1] ? arguments[1] : {},
                n = RegexParser.parseSQL(e),
                r = slicedToArray(n, 2);return parseDataToDateTime(r[0], r[1], t);
          } }, { key: "invalid", value: function value(t) {
            if (!t) throw new InvalidArgumentError("need to specify a reason the DateTime is invalid");if (Settings.throwOnInvalid) throw new InvalidDateTimeError(t);return new e({ invalidReason: t });
          } }, { key: "min", value: function value() {
            for (var e = arguments.length, t = Array(e), n = 0; n < e; n++) {
              t[n] = arguments[n];
            }return Util.bestBy(t, function (e) {
              return e.valueOf();
            }, Math.min);
          } }, { key: "max", value: function value() {
            for (var e = arguments.length, t = Array(e), n = 0; n < e; n++) {
              t[n] = arguments[n];
            }return Util.bestBy(t, function (e) {
              return e.valueOf();
            }, Math.max);
          } }, { key: "fromStringExplain", value: function value(e, t) {
            var n = arguments.length > 2 && void 0 !== arguments[2] ? arguments[2] : {};return new TokenParser(Locale.fromOpts(n)).explainParse(e, t);
          } }, { key: "DATE_SHORT", get: function get() {
            return Formats.DATE_SHORT;
          } }, { key: "DATE_MED", get: function get() {
            return Formats.DATE_MED;
          } }, { key: "DATE_FULL", get: function get() {
            return Formats.DATE_FULL;
          } }, { key: "DATE_HUGE", get: function get() {
            return Formats.DATE_HUGE;
          } }, { key: "TIME_SIMPLE", get: function get() {
            return Formats.TIME_SIMPLE;
          } }, { key: "TIME_WITH_SECONDS", get: function get() {
            return Formats.TIME_WITH_SECONDS;
          } }, { key: "TIME_WITH_SHORT_OFFSET", get: function get() {
            return Formats.TIME_WITH_SHORT_OFFSET;
          } }, { key: "TIME_WITH_LONG_OFFSET", get: function get() {
            return Formats.TIME_WITH_LONG_OFFSET;
          } }, { key: "TIME_24_SIMPLE", get: function get() {
            return Formats.TIME_24_SIMPLE;
          } }, { key: "TIME_24_WITH_SECONDS", get: function get() {
            return Formats.TIME_24_WITH_SECONDS;
          } }, { key: "TIME_24_WITH_SHORT_OFFSET", get: function get() {
            return Formats.TIME_24_WITH_SHORT_OFFSET;
          } }, { key: "TIME_24_WITH_LONG_OFFSET", get: function get() {
            return Formats.TIME_24_WITH_LONG_OFFSET;
          } }, { key: "DATETIME_SHORT", get: function get() {
            return Formats.DATETIME_SHORT;
          } }, { key: "DATETIME_SHORT_WITH_SECONDS", get: function get() {
            return Formats.DATETIME_SHORT_WITH_SECONDS;
          } }, { key: "DATETIME_MED", get: function get() {
            return Formats.DATETIME_MED;
          } }, { key: "DATETIME_MED_WITH_SECONDS", get: function get() {
            return Formats.DATETIME_MED_WITH_SECONDS;
          } }, { key: "DATETIME_FULL", get: function get() {
            return Formats.DATETIME_FULL;
          } }, { key: "DATETIME_FULL_WITH_SECONDS", get: function get() {
            return Formats.DATETIME_FULL_WITH_SECONDS;
          } }, { key: "DATETIME_HUGE", get: function get() {
            return Formats.DATETIME_HUGE;
          } }, { key: "DATETIME_HUGE_WITH_SECONDS", get: function get() {
            return Formats.DATETIME_HUGE_WITH_SECONDS;
          } }]), e;
      }();exports.DateTime = DateTime, exports.Duration = Duration, exports.Interval = Interval, exports.Info = Info, exports.Zone = Zone, exports.Settings = Settings;
    }, {}], 23: [function (require, module, exports) {
      var cachedSetTimeout,
          cachedClearTimeout,
          process = module.exports = {};function defaultSetTimout() {
        throw new Error("setTimeout has not been defined");
      }function defaultClearTimeout() {
        throw new Error("clearTimeout has not been defined");
      }!function () {
        try {
          cachedSetTimeout = "function" == typeof setTimeout ? setTimeout : defaultSetTimout;
        } catch (e) {
          cachedSetTimeout = defaultSetTimout;
        }try {
          cachedClearTimeout = "function" == typeof clearTimeout ? clearTimeout : defaultClearTimeout;
        } catch (e) {
          cachedClearTimeout = defaultClearTimeout;
        }
      }();function runTimeout(e) {
        if (cachedSetTimeout === setTimeout) return setTimeout(e, 0);if ((cachedSetTimeout === defaultSetTimout || !cachedSetTimeout) && setTimeout) return cachedSetTimeout = setTimeout, setTimeout(e, 0);try {
          return cachedSetTimeout(e, 0);
        } catch (t) {
          try {
            return cachedSetTimeout.call(null, e, 0);
          } catch (t) {
            return cachedSetTimeout.call(this, e, 0);
          }
        }
      }function runClearTimeout(e) {
        if (cachedClearTimeout === clearTimeout) return clearTimeout(e);if ((cachedClearTimeout === defaultClearTimeout || !cachedClearTimeout) && clearTimeout) return cachedClearTimeout = clearTimeout, clearTimeout(e);try {
          return cachedClearTimeout(e);
        } catch (t) {
          try {
            return cachedClearTimeout.call(null, e);
          } catch (t) {
            return cachedClearTimeout.call(this, e);
          }
        }
      }var currentQueue,
          queue = [],
          draining = !1,
          queueIndex = -1;function cleanUpNextTick() {
        draining && currentQueue && (draining = !1, currentQueue.length ? queue = currentQueue.concat(queue) : queueIndex = -1, queue.length && drainQueue());
      }function drainQueue() {
        if (!draining) {
          var e = runTimeout(cleanUpNextTick);draining = !0;for (var t = queue.length; t;) {
            for (currentQueue = queue, queue = []; ++queueIndex < t;) {
              currentQueue && currentQueue[queueIndex].run();
            }queueIndex = -1, t = queue.length;
          }currentQueue = null, draining = !1, runClearTimeout(e);
        }
      }process.nextTick = function (e) {
        var t = new Array(arguments.length - 1);if (arguments.length > 1) for (var r = 1; r < arguments.length; r++) {
          t[r - 1] = arguments[r];
        }queue.push(new Item(e, t)), 1 !== queue.length || draining || runTimeout(drainQueue);
      };function Item(e, t) {
        this.fun = e, this.array = t;
      }Item.prototype.run = function () {
        this.fun.apply(null, this.array);
      }, process.title = "browser", process.browser = !0, process.env = {}, process.argv = [], process.version = "", process.versions = {};function noop() {}process.on = noop, process.addListener = noop, process.once = noop, process.off = noop, process.removeListener = noop, process.removeAllListeners = noop, process.emit = noop, process.prependListener = noop, process.prependOnceListener = noop, process.listeners = function (e) {
        return [];
      }, process.binding = function (e) {
        throw new Error("process.binding is not supported");
      }, process.cwd = function () {
        return "/";
      }, process.chdir = function (e) {
        throw new Error("process.chdir is not supported");
      }, process.umask = function () {
        return 0;
      };
    }, {}], 24: [function (require, module, exports) {
      !function (n, r) {
        "use strict";
        var t = {};n.PubSub = t, function (n) {
          var r = {},
              t = -1;function e(n) {
            var r;for (r in n) {
              if (n.hasOwnProperty(r)) return !0;
            }return !1;
          }function o(n, r, t) {
            try {
              n(r, t);
            } catch (n) {
              setTimeout((e = n, function () {
                throw e;
              }), 0);
            }var e;
          }function i(n, r, t) {
            n(r, t);
          }function u(n, t, e, u) {
            var f,
                s = r[t],
                a = u ? i : o;if (r.hasOwnProperty(t)) for (f in s) {
              s.hasOwnProperty(f) && a(s[f], n, e);
            }
          }function f(n, t, o, i) {
            var f,
                s,
                a,
                c = (f = n, s = t, a = i, function () {
              var n = String(f),
                  r = n.lastIndexOf(".");for (u(f, f, s, a); -1 !== r;) {
                n = n.substr(0, r), r = n.lastIndexOf("."), u(f, n, s, a);
              }
            }),
                p = function (n) {
              var t = String(n),
                  o = Boolean(r.hasOwnProperty(t) && e(r[t])),
                  i = t.lastIndexOf(".");for (; !o && -1 !== i;) {
                t = t.substr(0, i), i = t.lastIndexOf("."), o = Boolean(r.hasOwnProperty(t) && e(r[t]));
              }return o;
            }(n);return !!p && (!0 === o ? c() : setTimeout(c, 0), !0);
          }n.publish = function (r, t) {
            return f(r, t, !1, n.immediateExceptions);
          }, n.publishSync = function (r, t) {
            return f(r, t, !0, n.immediateExceptions);
          }, n.subscribe = function (n, e) {
            if ("function" != typeof e) return !1;r.hasOwnProperty(n) || (r[n] = {});var o = "uid_" + String(++t);return r[n][o] = e, o;
          }, n.clearAllSubscriptions = function () {
            r = {};
          }, n.clearSubscriptions = function (n) {
            var t;for (t in r) {
              r.hasOwnProperty(t) && 0 === t.indexOf(n) && delete r[t];
            }
          }, n.unsubscribe = function (t) {
            var e,
                o,
                i,
                u = "string" == typeof t && (r.hasOwnProperty(t) || function (n) {
              var t;for (t in r) {
                if (r.hasOwnProperty(t) && 0 === t.indexOf(n)) return !0;
              }return !1;
            }(t)),
                f = !u && "string" == typeof t,
                s = "function" == typeof t,
                a = !1;if (!u) {
              for (e in r) {
                if (r.hasOwnProperty(e)) {
                  if (o = r[e], f && o[t]) {
                    delete o[t], a = t;break;
                  }if (s) for (i in o) {
                    o.hasOwnProperty(i) && o[i] === t && (delete o[i], a = !0);
                  }
                }
              }return a;
            }n.clearSubscriptions(t);
          };
        }(t), "function" == typeof define && define.amd ? define(function () {
          return t;
        }) : "object" == (typeof exports === "undefined" ? "undefined" : _typeof2(exports)) && (void 0 !== module && module.exports && (exports = module.exports = t), exports.PubSub = t, module.exports = exports = t);
      }("object" == (typeof window === "undefined" ? "undefined" : _typeof2(window)) && window || this);
    }, {}], 25: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var CircularHistogram_1 = require("./src/CircularHistogram");exports.CircularHistogram = CircularHistogram_1.CircularHistogram;var LinearHistogram_1 = require("./src/LinearHistogram");exports.LinearHistogram = LinearHistogram_1.LinearHistogram;
    }, { "./src/CircularHistogram": 26, "./src/LinearHistogram": 27 }], 26: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var SortedArray_1 = require("./SortedArray"),
          utils_1 = require("./utils");
      var CircularHistogram = function () {
        function CircularHistogram() {
          var t = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 64;

          var _this = this;

          var i = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : Unit.radians;
          var s = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : [];

          _classCallCheck(this, CircularHistogram);

          this.maxBins = 64, this.isWeighted = !0, this.isAdaptive = !0, this.itemCount = 0, this.limits = { min: void 0, max: void 0 }, this.modulo = Unit.radians, this.maxBins = t, this.modulo = i, this.bins = new SortedArray_1.default(s, function (t, i) {
            return t.center < i.center ? -1 : t.center > i.center ? 1 : 0;
          }), this.bins.forEach(function (t) {
            _this.itemCount += t.count;var i = _this.fromRadians(t.center);_this.limits.min = void 0 !== _this.limits.min ? Math.min(_this.limits.min, i) : i, _this.limits.max = void 0 !== _this.limits.max ? Math.max(_this.limits.max, i) : i;
          });
        }

        _createClass(CircularHistogram, [{
          key: "reset",
          value: function reset() {
            this.itemCount = 0;var t = this.bins.compareFunction;this.bins = new SortedArray_1.default(), this.bins.compareFunction = t, this.limits = { min: void 0, max: void 0 };
          }
        }, {
          key: "min",
          value: function min() {
            return this.limits.min;
          }
        }, {
          key: "max",
          value: function max() {
            return this.limits.max;
          }
        }, {
          key: "mean",
          value: function mean() {
            if (this.itemCount < 1) return;var t = this.bins.reduce(function (t, i) {
              return { sum: { sin: t.sum.sin + i.sum.sin, cos: t.sum.cos + i.sum.cos } };
            }, { sum: { sin: 0, cos: 0 } }),
                i = Math.atan2(t.sum.sin / this.itemCount, t.sum.cos / this.itemCount);return this.fromRadians(i);
          }
        }, {
          key: "variance",
          value: function variance() {
            if (this.itemCount < 2) return;var t = this.resultantLength();return void 0 !== t ? 1 - t : void 0;
          }
        }, {
          key: "angularVariance",
          value: function angularVariance() {
            if (this.itemCount < 2) return;var t = this.variance();return void 0 !== t ? 2 * t : void 0;
          }
        }, {
          key: "standardDeviation",
          value: function standardDeviation() {
            if (this.itemCount < 2) return;var t = this.resultantLength() || 0;return this.fromRadians(Math.sqrt(-2 * Math.log(t)));
          }
        }, {
          key: "angularStandardDeviation",
          value: function angularStandardDeviation() {
            if (this.itemCount < 2) return;var t = this.angularVariance();return void 0 !== t ? Math.sqrt(t) : void 0;
          }
        }, {
          key: "resultantLength",
          value: function resultantLength() {
            if (this.itemCount < 1) return;var t = this.bins.reduce(function (t, i) {
              return { sum: { sin: t.sum.sin + i.sum.sin, cos: t.sum.cos + i.sum.cos } };
            }, { sum: { sin: 0, cos: 0 } });return Math.sqrt(Math.pow(t.sum.sin, 2) + Math.pow(t.sum.cos, 2)) / this.itemCount;
          }
        }, {
          key: "shortestDistance",
          value: function shortestDistance(t, i) {
            var s = this.modulo / 2,
                n = this.normalizeHalf(t - i);return n > s ? n - this.modulo : n;
          }
        }, {
          key: "isBetween",
          value: function isBetween(t, i, s) {
            var n = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : !0;
            var e = n ? this.toRadians(t) : t,
                o = n ? this.toRadians(i) : i,
                r = n ? this.toRadians(s) : s;return o < r ? o <= e && e < r : o <= e || e < r;
          }
        }, {
          key: "density",
          value: function density(t) {
            var _this2 = this;

            var i = this.toRadians(t);if (this.itemCount <= this.maxBins) {
              var _t = this.nearestBin(i, !1);return _t && Math.abs(this.shortestDistance(_t.center, i)) < 1e-5 ? _t.count / this.itemCount : 0;
            }return this.bins.map(function (t) {
              return t.count / _this2.itemCount * utils_1.vonMisesDensity(i, t.center, Math.sqrt(t.spread));
            }).reduce(function (t, i) {
              return t + i;
            });
          }
        }, {
          key: "nearestBin",
          value: function nearestBin(t) {
            var i = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : !0;
            if (this.binCount < 1) return;var s = i ? this.toRadians(t) : t,
                n = new Bin(s),
                e = this.bins.indexFor(n),
                o = this.bins.get(e),
                r = this.bins.get(e - 1);return Math.abs(this.shortestDistance(o.center, s)) < Math.abs(this.shortestDistance(r.center, s)) ? o : r;
          }
        }, {
          key: "largestBin",
          value: function largestBin() {
            if (!(this.itemCount < 1)) return this.bins.reduce(function (t, i) {
              return t.count > i.count ? t : i;
            }, new Bin(0, -1));
          }
        }, {
          key: "maxBin",
          value: function maxBin() {
            if (!(this.itemCount < 1)) return this.bins.get(-1);
          }
        }, {
          key: "minBin",
          value: function minBin() {
            if (!(this.itemCount < 1)) return this.bins.get(0);
          }
        }, {
          key: "countItems",
          value: function countItems() {
            var _this3 = this;

            var t = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 0;
            var i = arguments[1];
            if (this.itemCount < 1) return 0;var s = void 0 !== i ? i : this.modulo;if (this.binCount < 2 || s - t === this.modulo) return this.itemCount;var n = this.toRadians(t),
                e = this.toRadians(s);if (n === e) return 0;var o = this.bins.filter(function (t) {
              return _this3.isBetween(t.center, n, e, !1);
            }).reduce(function (t, i) {
              return t + i.count;
            }, 0);if (this.itemCount <= this.maxBins) return o;var r = new Bin(n),
                a = this.bins.indexFor(r),
                h = this.bins.get(a),
                u = this.bins.get(a - 1),
                m = Math.abs(this.shortestDistance(h.center, u.center)),
                c = Math.abs(this.shortestDistance(n, u.center)),
                d = h.count - u.count,
                l = u.count + d / m * c,
                b = (u.count + l) / 2 * (c / m);return o += u.count / 2 - b, r = new Bin(e, 1), a = this.bins.indexFor(r), h = this.bins.get(a), u = this.bins.get(a - 1), m = Math.abs(this.shortestDistance(h.center, u.center)), c = Math.abs(this.shortestDistance(e, u.center)), d = h.count - u.count, l = u.count + d / m * c, o += (b = (u.count + l) / 2 * (c / m)) - h.count / 2;
          }
        }, {
          key: "toRadians",
          value: function toRadians(t) {
            var i = this.modulo === Unit.radians ? t % this.modulo : t % this.modulo / this.modulo * Unit.radians;return i < 0 ? i + Unit.radians : i;
          }
        }, {
          key: "fromRadians",
          value: function fromRadians(t) {
            var i = this.modulo === Unit.radians ? t % this.modulo : t % Unit.radians / Unit.radians * this.modulo;return i < 0 ? i + this.modulo : i;
          }
        }, {
          key: "pushFrom",
          value: function pushFrom(t) {
            var _iteratorNormalCompletion = true;
            var _didIteratorError = false;
            var _iteratorError = undefined;

            try {
              for (var _iterator = t[Symbol.iterator](), _step; !(_iteratorNormalCompletion = (_step = _iterator.next()).done); _iteratorNormalCompletion = true) {
                var i = _step.value;
                this.push(i, 1);
              }
            } catch (err) {
              _didIteratorError = true;
              _iteratorError = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion && _iterator.return) {
                  _iterator.return();
                }
              } finally {
                if (_didIteratorError) {
                  throw _iteratorError;
                }
              }
            }

            return this;
          }
        }, {
          key: "push",
          value: function push(t) {
            var i = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 1;
            var s = t % this.modulo;var n = this.limits.min,
                e = this.limits.max;this.limits.min = void 0 !== n ? Math.min(n, s) : s, this.limits.max = void 0 !== e ? Math.max(e, s) : s, s = this.toRadians(t);var o = new Bin(s, i);if (!this.isAdaptive || this.bins.includes(o)) {
              var _s = this.nearestBin(t);void 0 !== _s && (_s.count += i);
            } else this.bins.push(o), this.compressBins();return this.itemCount += i, this;
          }
        }, {
          key: "merge",
          value: function merge() {
            var i = this.limits.max,
                s = this.limits.min;
            for (var _len = arguments.length, t = Array(_len), _key = 0; _key < _len; _key++) {
              t[_key] = arguments[_key];
            }

            var _iteratorNormalCompletion2 = true;
            var _didIteratorError2 = false;
            var _iteratorError2 = undefined;

            try {
              for (var _iterator2 = t[Symbol.iterator](), _step2; !(_iteratorNormalCompletion2 = (_step2 = _iterator2.next()).done); _iteratorNormalCompletion2 = true) {
                var n = _step2.value;
                var _t2 = Array.from(this.bins).concat(Array.from(n.bins));this.bins = new SortedArray_1.default(_t2, this.bins.compareFunction), this.itemCount += n.itemCount, void 0 !== n.limits.max && (i = void 0 !== i ? Math.max(i, n.limits.max) : n.limits.max), void 0 !== n.limits.min && (s = void 0 !== s ? Math.min(s, n.limits.min) : n.limits.min);
              }
            } catch (err) {
              _didIteratorError2 = true;
              _iteratorError2 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion2 && _iterator2.return) {
                  _iterator2.return();
                }
              } finally {
                if (_didIteratorError2) {
                  throw _iteratorError2;
                }
              }
            }

            return this.compressBins(), this.limits = { min: s, max: i }, this;
          }
        }, {
          key: "combineBins",
          value: function combineBins(t) {
            var i = this.bins.get(t),
                s = this.bins.get(t - 1),
                n = new Bin(0);return n.sum = { sin: i.sum.sin + s.sum.sin, cos: i.sum.cos + s.sum.cos }, n.count = i.count + s.count, n;
          }
        }, {
          key: "compressBins",
          value: function compressBins() {
            for (; this.binCount > this.maxBins;) {
              var _t3 = 1 / 0,
                  i = 0;for (var _s2 = 0; _s2 < this.bins.length; _s2++) {
                var n = Math.abs(this.shortestDistance(this.bins.get(_s2).center, this.bins.get(_s2 - 1).center));n < _t3 && (_t3 = n, i = _s2);
              }var s = this.combineBins(i);this.bins.set(i - 1, s), this.bins.remove(i);
            }
          }
        }, {
          key: "normalizeHalf",
          value: function normalizeHalf(t) {
            var i = this.modulo / 2,
                s = (t + i) % this.modulo - i;return s < 0 ? s + this.modulo : s;
          }
        }, {
          key: "binCount",
          get: function get() {
            return this.bins.length;
          }
        }, {
          key: "isEmpty",
          get: function get() {
            return this.bins.length < 1;
          }
        }]);

        return CircularHistogram;
      }();

      exports.CircularHistogram = CircularHistogram, function (t) {
        t.Bin = function () {
          function _class(t) {
            var i = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 1;

            _classCallCheck(this, _class);

            this.count = 0, this.sum = { sin: 0, cos: 0 }, this.sum = { sin: Math.sin(t), cos: Math.cos(t) }, this.count = i;
          }

          _createClass(_class, [{
            key: "center",
            get: function get() {
              var t = Math.atan2(this.sum.sin, this.sum.cos);return t < 0 ? t + i.radians : t;
            }
          }, {
            key: "spread",
            get: function get() {
              var t = Math.sqrt(Math.pow(this.sum.sin, 2) + Math.pow(this.sum.cos, 2)) / this.count;return utils_1.Bessel.inverseRatio(t) || 0;
            }
          }]);

          return _class;
        }();var i = void 0;(s = i = t.Unit || (t.Unit = {}))[s.radians = 2 * Math.PI] = "radians", s[s.degrees = 360] = "degrees", s[s.secondsOfDay = 86400] = "secondsOfDay", s[s.minutesOfDay = 1440] = "minutesOfDay", s[s.hoursOfDay = 24] = "hoursOfDay", s[s.daysOfWeek = 7] = "daysOfWeek", s[s.daysOfYear = 365] = "daysOfYear", s[s.monthsOfYear = 12] = "monthsOfYear";var s;
      }(CircularHistogram = exports.CircularHistogram || (exports.CircularHistogram = {}));var Bin = CircularHistogram.Bin,
          Unit = CircularHistogram.Unit;
    }, { "./SortedArray": 28, "./utils": 29 }], 27: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var SortedArray_1 = require("./SortedArray"),
          utils_1 = require("./utils");
      var LinearHistogram = function () {
        function LinearHistogram() {
          var _this4 = this;

          var t = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 64;
          var i = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : [];

          _classCallCheck(this, LinearHistogram);

          this.maxBins = 64, this.isWeighted = !1, this.isAdaptive = !0, this.itemCount = 0, this.limits = { min: void 0, max: void 0 }, this.maxBins = t, this.bins = new SortedArray_1.default(i, function (t, i) {
            return t.center < i.center ? -1 : t.center > i.center ? 1 : 0;
          }), this.bins.forEach(function (t) {
            _this4.itemCount += t.count, _this4.limits.min = void 0 !== _this4.limits.min ? Math.min(_this4.limits.min, t.center) : t.center, _this4.limits.max = void 0 !== _this4.limits.max ? Math.max(_this4.limits.max, t.center) : t.center;
          });
        }

        _createClass(LinearHistogram, [{
          key: "reset",
          value: function reset() {
            this.itemCount = 0;var t = this.bins.compareFunction;this.bins = new SortedArray_1.default(), this.bins.compareFunction = t, this.limits = { min: NaN, max: NaN };
          }
        }, {
          key: "min",
          value: function min() {
            return this.limits.min;
          }
        }, {
          key: "max",
          value: function max() {
            return this.limits.max;
          }
        }, {
          key: "mean",
          value: function mean() {
            if (!(this.itemCount < 1)) return this.bins.reduce(function (t, i) {
              return t + i.sum;
            }, 0) / this.itemCount;
          }
        }, {
          key: "variance",
          value: function variance() {
            if (this.itemCount < 2) return;var t = this.mean();return void 0 !== t ? this.bins.reduce(function (i, s) {
              return Math.pow(s.center - t, 2) * s.count + i;
            }, 0) / this.itemCount : void 0;
          }
        }, {
          key: "standardDeviation",
          value: function standardDeviation() {
            var t = this.variance();return void 0 !== t ? Math.sqrt(t) : void 0;
          }
        }, {
          key: "density",
          value: function density(t) {
            var _this5 = this;

            if (this.itemCount <= this.maxBins) {
              var i = this.nearestBin(t);return i && Math.abs(LinearHistogram.diffBins(i, new Bin(t))) < 1e-5 ? i.count / this.itemCount : 0;
            }return this.bins.filter(function (i) {
              return i.count > 1 || i.center === t;
            }).map(function (i) {
              return i.count / _this5.itemCount * utils_1.gaussianDensity(t, i.center, Math.sqrt(i.spread));
            }).reduce(function (t, i) {
              return t + i;
            });
          }
        }, {
          key: "nearestBin",
          value: function nearestBin(t) {
            if (this.binCount < 1) return;var i = new Bin(t),
                s = this.bins.indexFor(i),
                n = this.bins.get(s);if (0 === s) return n;var e = this.bins.get(s - 1);return s === this.bins.length ? e : Math.abs(LinearHistogram.diffBins(n, i)) < Math.abs(LinearHistogram.diffBins(e, i)) ? n : e;
          }
        }, {
          key: "largestBin",
          value: function largestBin() {
            if (!(this.itemCount < 1)) return this.bins.reduce(function (t, i) {
              return t.count > i.count ? t : i;
            }, new Bin(0, -1));
          }
        }, {
          key: "maxBin",
          value: function maxBin() {
            if (!(this.itemCount < 1)) return this.bins.get(-1);
          }
        }, {
          key: "minBin",
          value: function minBin() {
            if (!(this.itemCount < 1)) return this.bins.get(0);
          }
        }, {
          key: "countItems",
          value: function countItems(t, i) {
            if (this.itemCount < 1) return 0;var s = this.max(),
                n = void 0 !== i ? i : void 0 !== s ? s : t,
                e = t < n ? t : n,
                r = n > e ? n : t;return this.binCount < 2 ? this.itemCount : this.cumulativeCount(r) - this.cumulativeCount(e);
          }
        }, {
          key: "cumulativeCount",
          value: function cumulativeCount(t) {
            if (this.itemCount < 1) return 0;var i = this.max(),
                s = this.min();if (t >= (void 0 !== i ? i : -1 / 0)) return this.itemCount;if (t <= (void 0 !== s ? s : 1 / 0)) return 0;var n = this.bins.filter(function (i) {
              return i.center <= t;
            }).reduce(function (t, i) {
              return t + i.count;
            }, 0);if (this.itemCount <= this.maxBins) return n;var e = new Bin(t),
                r = this.bins.indexFor(e),
                o = r === this.bins.length ? this.bins.get(r - 1) : this.bins.get(r);if (o.center === t) return n;var h = 0 === r ? this.bins.get(r) : this.bins.get(r - 1),
                m = o.center - h.center,
                u = t - h.center,
                a = o.count - h.count,
                c = h.count + a / m * u,
                d = h === this.minBin() ? h.count / 2 : n - h.count;return d + (h.count + c) / 2 * (u / m);
          }
        }, {
          key: "pushFrom",
          value: function pushFrom(t) {
            var _iteratorNormalCompletion3 = true;
            var _didIteratorError3 = false;
            var _iteratorError3 = undefined;

            try {
              for (var _iterator3 = t[Symbol.iterator](), _step3; !(_iteratorNormalCompletion3 = (_step3 = _iterator3.next()).done); _iteratorNormalCompletion3 = true) {
                var i = _step3.value;
                this.push(i, 1);
              }
            } catch (err) {
              _didIteratorError3 = true;
              _iteratorError3 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion3 && _iterator3.return) {
                  _iterator3.return();
                }
              } finally {
                if (_didIteratorError3) {
                  throw _iteratorError3;
                }
              }
            }

            return this;
          }
        }, {
          key: "push",
          value: function push(t) {
            var i = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 1;
            var s = this.limits.min,
                n = this.limits.max;this.limits.min = void 0 !== s ? Math.min(s, t) : t, this.limits.max = void 0 !== n ? Math.max(n, t) : t;var e = new Bin(t, i);if (!this.isAdaptive || this.bins.includes(e)) {
              var _s3 = this.nearestBin(t);void 0 !== _s3 && (_s3.count += i, _s3.sum += t);
            } else this.bins.push(e), this.compressBins();return this.itemCount += i, this;
          }
        }, {
          key: "merge",
          value: function merge() {
            var i = this.limits.max,
                s = this.limits.min;
            for (var _len2 = arguments.length, t = Array(_len2), _key2 = 0; _key2 < _len2; _key2++) {
              t[_key2] = arguments[_key2];
            }

            var _iteratorNormalCompletion4 = true;
            var _didIteratorError4 = false;
            var _iteratorError4 = undefined;

            try {
              for (var _iterator4 = t[Symbol.iterator](), _step4; !(_iteratorNormalCompletion4 = (_step4 = _iterator4.next()).done); _iteratorNormalCompletion4 = true) {
                var n = _step4.value;
                var _t4 = Array.from(this.bins).concat(Array.from(n.bins));this.bins = new SortedArray_1.default(_t4, this.bins.compareFunction), this.itemCount += n.itemCount, void 0 !== n.limits.max && (i = void 0 !== i ? Math.max(i, n.limits.max) : n.limits.max), void 0 !== n.limits.min && (s = void 0 !== s ? Math.min(s, n.limits.min) : n.limits.min);
              }
            } catch (err) {
              _didIteratorError4 = true;
              _iteratorError4 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion4 && _iterator4.return) {
                  _iterator4.return();
                }
              } finally {
                if (_didIteratorError4) {
                  throw _iteratorError4;
                }
              }
            }

            return this.compressBins(), this.limits = { min: s, max: i }, this;
          }
        }, {
          key: "compressBins",
          value: function compressBins() {
            for (; this.binCount > this.maxBins;) {
              var _t5 = 1 / 0,
                  i = 0;var s = this.bins.entries();var n = s.next().value;var _iteratorNormalCompletion5 = true;
              var _didIteratorError5 = false;
              var _iteratorError5 = undefined;

              try {
                for (var _iterator5 = s[Symbol.iterator](), _step5; !(_iteratorNormalCompletion5 = (_step5 = _iterator5.next()).done); _iteratorNormalCompletion5 = true) {
                  var _e3 = _step5.value;
                  var _s4 = Math.abs(LinearHistogram.diffBins(_e3[1], n[1], this.isWeighted));_s4 < _t5 && (_t5 = _s4, i = _e3[0]), n = _e3;
                }
              } catch (err) {
                _didIteratorError5 = true;
                _iteratorError5 = err;
              } finally {
                try {
                  if (!_iteratorNormalCompletion5 && _iterator5.return) {
                    _iterator5.return();
                  }
                } finally {
                  if (_didIteratorError5) {
                    throw _iteratorError5;
                  }
                }
              }

              var e = LinearHistogram.combineBins(this.bins.get(i), this.bins.get(i - 1));this.bins.set(i - 1, e), this.bins.remove(i);
            }
          }
        }, {
          key: "binCount",
          get: function get() {
            return this.bins.length;
          }
        }, {
          key: "isEmpty",
          get: function get() {
            return this.bins.length < 1;
          }
        }], [{
          key: "diffBins",
          value: function diffBins(t, i) {
            var s = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : !1;
            var n = Math.pow(i.center - t.center, 2);return s && (n *= Math.log(Math.E + Math.min(t.count, i.count))), n;
          }
        }, {
          key: "combineBins",
          value: function combineBins(t, i) {
            var s = new Bin();s.sum = t.sum + i.sum, s.count = t.count + i.count;var n = Math.pow(t.center - i.center, 2) * t.count * i.count / s.count;return s.spread = t.spread + i.spread + n, s;
          }
        }]);

        return LinearHistogram;
      }();

      exports.LinearHistogram = LinearHistogram, function (t) {
        t.Bin = function () {
          function _class2() {
            var t = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : NaN;
            var i = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 1;

            _classCallCheck(this, _class2);

            this.spread = 0, this.count = 0, this.sum = 0, this.sum = t * i, this.count = i;
          }

          _createClass(_class2, [{
            key: "center",
            get: function get() {
              return this.sum / this.count;
            }
          }]);

          return _class2;
        }();
      }(LinearHistogram = exports.LinearHistogram || (exports.LinearHistogram = {}));var Bin = LinearHistogram.Bin;
    }, { "./SortedArray": 28, "./utils": 29 }], 28: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });
      var SortedArray = function () {
        function SortedArray() {
          var t = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : [];
          var r = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : SortedArray.defaultCompare;
          var e = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : !1;

          _classCallCheck(this, SortedArray);

          this.compareFunction = SortedArray.defaultCompare, this.data = t, e || this.data.sort(r), this.compareFunction = r;
        }

        _createClass(SortedArray, [{
          key: "get",
          value: function get(t) {
            return this.data[this.wrapIndex(t)];
          }
        }, {
          key: "set",
          value: function set(t, r) {
            this.data[this.wrapIndex(t)] = r;
          }
        }, {
          key: Symbol.iterator,
          value: function value() {
            return this.data[Symbol.iterator]();
          }
        }, {
          key: "entries",
          value: function entries() {
            return this.data.entries();
          }
        }, {
          key: "reduce",
          value: function reduce(t, r) {
            return void 0 !== r ? this.data.reduce(t, r) : this.data.reduce(t);
          }
        }, {
          key: "map",
          value: function map(t, r) {
            return this.data.map(t, r);
          }
        }, {
          key: "forEach",
          value: function forEach(t, r) {
            return this.data.forEach(t, r);
          }
        }, {
          key: "filter",
          value: function filter(t, r) {
            return new SortedArray(this.data.filter(t, r), this.compareFunction, !0);
          }
        }, {
          key: "remove",
          value: function remove(t) {
            var r = this.data.splice(t, 1);return this.data.sort(this.compareFunction), r[0];
          }
        }, {
          key: "indexFor",
          value: function indexFor(t) {
            if (this.length < 1) return this.length;var r = 0,
                e = this.length - 1;for (; r <= e;) {
              var a = r + Math.floor((e - r) / 2),
                  i = this.data[a],
                  s = this.compareFunction(i, t);if (s < 0) r = a + 1;else {
                if (!(s > 0)) return a;e = a - 1;
              }
            }return r;
          }
        }, {
          key: "push",
          value: function push(t) {
            var r = this.data.push(t) - 1;for (; r && !(this.compareFunction(t, this.data[r - 1]) > 0);) {
              this.data[r] = this.data[r - 1], this.data[r - 1] = t, r--;
            }return this.length;
          }
        }, {
          key: "includes",
          value: function includes(t) {
            return this.equalTo(t) > -1;
          }
        }, {
          key: "equalTo",
          value: function equalTo(t) {
            var r = this.indexFor(t);return this.data[r] && 0 === this.compareFunction(this.data[r], t) ? r : -1;
          }
        }, {
          key: "wrapIndex",
          value: function wrapIndex(t) {
            var r = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : !0;
            if (r) {
              if (t < 0) return this.wrapIndex(this.length + t, !0);if (t >= this.length && 0 !== this.length) return this.wrapIndex(t - this.length, !0);
            }return t;
          }
        }, {
          key: "length",
          get: function get() {
            return this.data.length;
          }
        }], [{
          key: "defaultCompare",
          value: function defaultCompare(t, r) {
            return t < r ? -1 : t > r ? 1 : 0;
          }
        }]);

        return SortedArray;
      }();

      exports.default = SortedArray;
    }, {}], 29: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Bessel;!function (t) {
        t.I0 = function (t) {
          var e = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : !0;
          function s(t, e) {
            return t.reduce(function (t, s) {
              return e * t + s;
            });
          }var n = [1, 3.5156229, 3.0899424, 1.2067492, .2659732, .0360768, .0045813].reverse(),
              r = [.39894228, .01328592, .00225319, -.00157565, .00916281, -.02057706, .02635537, -.01647633, .00392377].reverse();if (t <= 3.75) return (e ? Math.exp(-t) : 1) * s(n, t * t / 14.0625);if (t >= 710) return 1 / Math.sqrt(2 * Math.PI * t);{
            var _n = Math.exp(Math.abs(t)) / Math.sqrt(Math.abs(t)) * s(r, 3.75 / Math.abs(t));return (e ? Math.exp(-t) : 1) * _n;
          }
        };t.inverseRatio = function (t) {
          if (void 0 === t) return t;if (t < 0 || t > 1) throw Error("x must be in the interval between 0 and 1.");return t < .53 ? 2 * t + Math.pow(t, 3) + 5 * Math.pow(t, 5) / 6 : t < .85 ? 1.39 * t - .4 + .43 / (1 - t) : 1 / (Math.pow(t, 3) - 4 * Math.pow(t, 2) + 3 * t);
        };
      }(Bessel = exports.Bessel || (exports.Bessel = {}));function vonMisesDensity(t, e, s) {
        var n = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : 1;
        return 0 === s ? n / (2 * Math.PI) : s < 1e5 ? n / (2 * Math.PI * Bessel.I0(s, !0)) * Math.pow(Math.exp(Math.cos(t - e) - 1), s) : (t - e) % (2 * Math.PI) == 0 ? 1 / 0 : 0;
      }exports.vonMisesDensity = vonMisesDensity;function gaussianDensity(t, e, s) {
        if (2 * s == 0) return 1 / 0;var n = -Math.pow(t - e, 2) / (2 * s),
            r = Math.exp(n);return 1 / Math.sqrt(2 * Math.PI * s) * r;
      }exports.gaussianDensity = gaussianDensity;
    }, {}], 30: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Cycle_1 = require("./src/Cycle");exports.Cycle = Cycle_1.Cycle;var Cycles = require("./src/Cycles");exports.Cycles = Cycles;
    }, { "./src/Cycle": 31, "./src/Cycles": 32 }], 31: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var CycleAdditionStatus,
          uuid = require("uuid"),
          luxon_1 = require("luxon");!function (t) {
        t[t.success = 0] = "success", t[t.broken = 1] = "broken", t[t.complete = 2] = "complete";
      }(CycleAdditionStatus = exports.CycleAdditionStatus || (exports.CycleAdditionStatus = {}));var Cycle = function () {
        function t(t, s, i) {
          this.initialAssociation = i, this.id = uuid(), this.observations = 1, this.ends = [], this.starts = [], this.states = [t], this.timestamp = s, this.hash = this.getHash();
        }return t.prototype.addState = function (t, s, i, e) {
          if (this.finalState() === t) {
            var n = 0 === this.ends.length ? 0 : this.ends[this.ends.length - 1];this.ends.push(this.getEpoch(i) - (this.getEpoch(this.timestamp) + n));var h = 0 === this.starts.length ? 0 : this.starts[this.starts.length - 1];return this.starts.push(this.getEpoch(e) - (this.getEpoch(this.timestamp) + h)), this.states.push(s), this.complete() ? (this.hash = this.getHash(), CycleAdditionStatus.complete) : CycleAdditionStatus.success;
          }return CycleAdditionStatus.broken;
        }, t.prototype.contains = function (t) {
          return this.states.indexOf(t) > -1 || this.initialAssociation === t;
        }, t.prototype.complete = function () {
          return this.states.length > 0 && void 0 !== this.initialAssociation && this.states[this.states.length - 1] === this.initialAssociation;
        }, t.prototype.clone = function () {
          var s = new t(this.states[0], this.timestamp, this.initialAssociation);s.id = this.id, s.observations = this.observations, s.ends = [];for (var i = 0; i < this.ends.length; i++) {
            s.ends[i] = this.ends[i];
          }s.starts = [];for (i = 0; i < this.starts.length; i++) {
            s.starts[i] = this.starts[i];
          }s.states = [];for (i = 0; i < this.states.length; i++) {
            s.states[i] = this.states[i];
          }return s.timestamp = this.timestamp, s.hash = this.hash, s;
        }, t.prototype.finalState = function () {
          if (this.states.length > 0) return this.states[this.states.length - 1];
        }, t.prototype.merge = function (t, s) {
          for (var i = this.states.map(function (t, i) {
            return t === s ? i : -1;
          }).filter(function (t) {
            return t > -1;
          }).sort(function (t, s) {
            return s - t;
          }), e = 0, n = i; e < n.length; e++) {
            var h = n[e];this.states[h] = t;
          }if (i.length > 0 && this.deduplicate(), t === this.initialAssociation || s === this.initialAssociation) {
            this.initialAssociation = t;var o = void 0;for (h = 1; h < this.states.length - 1; h++) {
              if (this.states[h] === this.initialAssociation) {
                o = h;break;
              }
            }void 0 !== o && (this.states.length = o + 1, this.ends.length = o, this.starts.length = o);
          }return this.hash = this.getHash(), !0 === this.complete() && this.states.length <= 2 || !1 === this.complete() && this.states.length <= 1 ? CycleAdditionStatus.broken : this.complete() ? CycleAdditionStatus.complete : CycleAdditionStatus.success;
        }, t.prototype.remove = function (t) {
          var s = this.states.map(function (s, i) {
            return s === t ? i : -1;
          }).filter(function (t) {
            return t > -1;
          }).sort(function (t, s) {
            return s - t;
          });if (s.length > 0) {
            for (var i = 0, e = s; i < e.length; i++) {
              var n = e[i];this.states.splice(n, 1), this.ends.splice(n, 1), this.starts.splice(n - 1, 1);
            }this.deduplicate();
          }return this.hash = this.getHash(), t === this.initialAssociation || !0 === this.complete() && this.states.length <= 2 || !1 === this.complete() && this.states.length <= 1 ? CycleAdditionStatus.broken : this.complete() ? CycleAdditionStatus.complete : CycleAdditionStatus.success;
        }, t.prototype.stopsLeft = function (t) {
          if (this.contains(t) && this.states[0] !== t) {
            for (var s = [], i = 0; i < this.states.length; i++) {
              this.states[i] === t && s.push(this.states.length - i - 1);
            }return s;
          }
        }, t.prototype.timeAfter = function (t) {
          if (this.contains(t) && this.states[0] !== t) {
            for (var s = this.starts[this.starts.length - 1], i = [], e = 0; e < this.states.length; e++) {
              this.states[e] === t && i.push(s - this.starts[e]);
            }return i;
          }
        }, t.prototype.deduplicate = function () {
          var t,
              s = this.states.map(function (s, i) {
            return s === t ? (t = s, i) : (t = s, -1);
          }).filter(function (t) {
            return t > -1;
          }).sort(function (t, s) {
            return s - t;
          });if (s.length > 0) for (var i = 0, e = s; i < e.length; i++) {
            var n = e[i];this.states.splice(n, 1), this.ends.splice(n, 1), this.starts.splice(n - 1, 1);
          }
        }, t.prototype.getHash = function () {
          for (var t = this.states.join(""), s = 352654597, i = s, e = 0; e < t.length && (s = (s << 5) + s + (s >> 27) ^ t.charCodeAt(e), e !== t.length - 1);) {
            i = (i << 5) + i + (i >> 27) ^ t.charCodeAt(e + 1), e += 2;
          }return s + 1566083941 * i;
        }, t.prototype.getEpoch = function (t) {
          return luxon_1.DateTime.fromISO(t).valueOf();
        }, t;
      }();exports.Cycle = Cycle;
    }, { "luxon": 22, "uuid": 71 }], 32: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Cycle_1 = require("./Cycle"),
          luxon_1 = require("luxon"),
          Manager = function () {
        function i(i, t) {
          this.cycles = i, this.working = t;
        }return i.prototype.add = function (i, t, s, e) {
          if (void 0 === this.working) this.newWorkingCycle(i, t, s, e);else switch (this.working.addState(i, t, s, e)) {case Cycle_1.CycleAdditionStatus.broken:
              this.working = void 0, this.newWorkingCycle(i, t, s, e);break;case Cycle_1.CycleAdditionStatus.complete:
              if (void 0 === this.initialAssociation) break;if (this.working.initialAssociation !== this.initialAssociation) {
                this.working = void 0;break;
              }var o = this.get(this.working.hash);void 0 !== o ? (o.observations += 1, o.starts = this.working.starts.slice(), o.ends = this.working.ends.slice(), o.timestamp = this.working.timestamp) : this.cycles.push(this.working.clone()), this.working = void 0;break;case Cycle_1.CycleAdditionStatus.success:}
        }, i.prototype.getCurrentCycles = function () {
          var i = this;return this.cycles.filter(function (t) {
            return t.initialAssociation === i.initialAssociation;
          });
        }, i.prototype.merge = function (i, t) {
          for (var s = 0, e = this.cycles.filter(function (i) {
            return i.contains(t);
          }); s < e.length; s++) {
            var o = e[s];o.merge(i, t) === Cycle_1.CycleAdditionStatus.broken && this.cycles.splice(this.cycles.indexOf(o), 1);
          }if (void 0 !== this.working && this.working.contains(t)) switch (this.working.merge(i, t)) {case Cycle_1.CycleAdditionStatus.complete:
              this.cycles.push(this.working.clone()), this.working = void 0;break;case Cycle_1.CycleAdditionStatus.broken:
              this.working = void 0;}t === this.initialAssociation && (this.initialAssociation = i);
        }, i.prototype.remove = function (i) {
          for (var t = 0, s = this.cycles.filter(function (t) {
            return t.contains(i);
          }); t < s.length; t++) {
            var e = s[t];e.remove(i) === Cycle_1.CycleAdditionStatus.broken && this.cycles.splice(this.cycles.indexOf(e), 1);
          }if (void 0 !== this.working && this.working.contains(i)) switch (this.working.remove(i)) {case Cycle_1.CycleAdditionStatus.complete:
              this.cycles.push(this.working.clone()), this.working = void 0;break;case Cycle_1.CycleAdditionStatus.broken:
              this.working = void 0;}
        }, i.prototype.setInitialAssociation = function (i) {
          if (this.initialAssociation = i, void 0 !== this.working && this.working.initialAssociation !== i) if (this.working.states.indexOf(this.initialAssociation) < 0) this.working = void 0;else {
            var t = this.working.clone();this.working = void 0;for (var s = 0; s < t.states.length - 1; s++) {
              var e = t.states[s],
                  o = t.states[s + 1],
                  n = t.getEpoch(t.timestamp) + t.starts[s],
                  r = luxon_1.DateTime.fromMillis(n).toISO(),
                  c = t.getEpoch(t.timestamp) + t.ends[s],
                  a = luxon_1.DateTime.fromMillis(c).toISO();this.add(e, o, a, r);
            }
          }
        }, i.prototype.get = function (i) {
          return this.cycles.filter(function (t) {
            return t.hash === i;
          })[0];
        }, i.prototype.newWorkingCycle = function (i, t, s, e) {
          if (void 0 === this.initialAssociation || this.initialAssociation === i) {
            var o = new Cycle_1.Cycle(i, s, this.initialAssociation);o.addState(i, t, s, e), this.working = o;
          }
        }, i;
      }();exports.Manager = Manager;
    }, { "./Cycle": 31, "luxon": 22 }], 33: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var GPS = require("./src/GPS");exports.GPS = GPS;var WiFi = require("./src/WiFi");exports.WiFi = WiFi;var Motion = require("./src/Motion");exports.Motion = Motion;var VisitAction_1 = require("./src/VisitAction");exports.VisitAction = VisitAction_1.VisitAction;var StateManager_1 = require("./src/StateManager");exports.State = StateManager_1.State, exports.StateType = StateManager_1.StateType, exports.PlaceState = StateManager_1.PlaceState, exports.TripState = StateManager_1.TripState, exports.UnknownState = StateManager_1.UnknownState;var DwellSummary_1 = require("./src/DwellSummary");exports.DwellSummary = DwellSummary_1.default;var TripSummary_1 = require("./src/TripSummary");exports.TripSummary = TripSummary_1.default;
    }, { "./src/DwellSummary": 34, "./src/GPS": 35, "./src/Motion": 36, "./src/StateManager": 37, "./src/TripSummary": 39, "./src/VisitAction": 40, "./src/WiFi": 41 }], 34: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug"),
          Summary_1 = require("./Summary");
      var DwellSummary = function (_Summary_1$default) {
        _inherits(DwellSummary, _Summary_1$default);

        _createClass(DwellSummary, null, [{
          key: "fromJSON",
          value: function fromJSON(r) {
            if (r) try {
              return new DwellSummary(r.start, r.end, r.place);
            } catch (r) {
              rug.log(r.toString(), "Error parsing DwellSummary");
            }
          }
        }]);

        function DwellSummary(r, e, t) {
          var _this6;

          _classCallCheck(this, DwellSummary);

          (_this6 = _possibleConstructorReturn(this, (DwellSummary.__proto__ || Object.getPrototypeOf(DwellSummary)).call(this, r, e)), _this6), _this6.place = t;return _this6;
        }

        return DwellSummary;
      }(Summary_1.default);

      exports.default = DwellSummary;
    }, { "./Summary": 38, "textile-rug": 57 }], 35: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var geo = require("geolib"),
          rug = require("textile-rug"),
          DwellSummary_1 = require("./DwellSummary"),
          TripSummary_1 = require("./TripSummary"),
          VisitAction_1 = require("./VisitAction"),
          Motion_1 = require("./Motion"),
          StateManager_1 = require("./StateManager"),
          luxon_1 = require("luxon");
      var Manager = function (_StateManager_1$State) {
        _inherits(Manager, _StateManager_1$State);

        function Manager() {
          var _this7;

          _classCallCheck(this, Manager);

          (_this7 = _possibleConstructorReturn(this, (Manager.__proto__ || Object.getPrototypeOf(Manager)).apply(this, arguments)), _this7), _this7.type = "gps";return _this7;
        }

        _createClass(Manager, [{
          key: "add",
          value: function add(t, e) {
            switch (t.action.type) {case VisitAction_1.VisitAction.Type.arrive:
                if (this.state instanceof StateManager_1.PlaceState && this.state.at === e) return !1;if (!t.action.arrivalTime) return !1;if (this.state instanceof StateManager_1.TripState) {
                  var _a = { timestamp: t.action.arrivalTime, location: t.location };this.updateTrip(_a);var i = new TripSummary_1.default(this.state.started, t.action.arrivalTime, this.state.from, e, this.state.dwellSummary, this.state.distance, Motion_1.ActivityRecord.primaryMode(this.state.activityRecords || []));this.state = new StateManager_1.PlaceState(t.action.arrivalTime, e, i), this.publish("trips.gps.summary", i);break;
                }this.state = new StateManager_1.PlaceState(t.action.arrivalTime, e);break;case VisitAction_1.VisitAction.Type.depart:
                if (this.state instanceof StateManager_1.TripState && this.state.from === e) return !1;if (!t.action.departureTime) return !1;var a = { timestamp: t.action.departureTime, location: t.location };if (this.state instanceof StateManager_1.PlaceState && this.state.at === e) {
                  var _i = new DwellSummary_1.default(this.state.started, t.action.departureTime, this.state.at);this.state = new StateManager_1.TripState(t.action.departureTime, e, _i, [a], 0, []), this.publish("places.gps.summary", _i);break;
                }this.state = new StateManager_1.TripState(t.action.departureTime, e, void 0, [a], 0, []);}return this.publishChange(), !0;
          }
        }, {
          key: "updateTrip",
          value: function updateTrip(t, e) {
            if (this.state instanceof StateManager_1.TripState) {
              if (this.state.route || (this.state.route = []), this.state.route.length > 0) {
                var _e4 = this.state.route[this.state.route.length - 1];this.state.distance || (this.state.distance = 0), this.state.distance += geo.getDistance(_e4.location, t.location);
              }this.state.route.push(t), e = e || [], this.state.activityRecords || (this.state.activityRecords = []);var _iteratorNormalCompletion6 = true;
              var _didIteratorError6 = false;
              var _iteratorError6 = undefined;

              try {
                for (var _iterator6 = e[Symbol.iterator](), _step6; !(_iteratorNormalCompletion6 = (_step6 = _iterator6.next()).done); _iteratorNormalCompletion6 = true) {
                  var _t6 = _step6.value;
                  this.state.activityRecords.push(_t6);
                }
              } catch (err) {
                _didIteratorError6 = true;
                _iteratorError6 = err;
              } finally {
                try {
                  if (!_iteratorNormalCompletion6 && _iterator6.return) {
                    _iterator6.return();
                  }
                } finally {
                  if (_didIteratorError6) {
                    throw _iteratorError6;
                  }
                }
              }

              this.publish("trips.gps.waypoint", { route: this.state.route, distance: this.state.started, duration: this.duration(luxon_1.DateTime.local().toISO()), mode: Motion_1.ActivityRecord.primaryMode(this.state.activityRecords) });
            }
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(t) {
            try {
              return StateManager_1.StateManager._fromJSON(Manager, t);
            } catch (t) {
              return rug.log(t.toString(), "Error parsing GPS.Manager"), new Manager();
            }
          }
        }]);

        return Manager;
      }(StateManager_1.StateManager);

      exports.Manager = Manager;
    }, { "./DwellSummary": 34, "./Motion": 36, "./StateManager": 37, "./TripSummary": 39, "./VisitAction": 40, "geolib": 21, "luxon": 22, "textile-rug": 57 }], 36: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug");var ActivityType;!function (t) {
        t.unknown = "unknown", t.stationary = "stationary", t.walking = "walking", t.running = "running", t.automotive = "automotive", t.cycling = "cycling";
      }(ActivityType = exports.ActivityType || (exports.ActivityType = {}));var ActivityConfidence;!function (t) {
        t[t.low = 0] = "low", t[t.medium = 1] = "medium", t[t.high = 2] = "high";
      }(ActivityConfidence = exports.ActivityConfidence || (exports.ActivityConfidence = {}));
      var ActivityRecord = function () {
        _createClass(ActivityRecord, [{
          key: "activity",
          get: function get() {
            return this.walking ? ActivityType.walking : this.running ? ActivityType.running : this.cycling ? ActivityType.cycling : this.automotive ? ActivityType.automotive : this.stationary ? ActivityType.stationary : ActivityType.unknown;
          }
        }, {
          key: "hasKnownType",
          get: function get() {
            return !this.unknown && (this.stationary || this.walking || this.running || this.automotive || this.cycling);
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(t) {
            if (t) try {
              return new ActivityRecord(t.stationary, t.walking, t.running, t.automotive, t.cycling, t.unknown, t.timestamp, t.confidence);
            } catch (t) {
              rug.log(t.toString(), "Error parsing ActivityRecord");
            }
          }
        }, {
          key: "fromCompactJSON",
          value: function fromCompactJSON(t) {
            if (t) try {
              return new ActivityRecord(1 === t.value[0], 1 === t.value[1], 1 === t.value[2], 1 === t.value[3], 1 === t.value[4], 1 === t.value[5], t.timestamp, t.confidence);
            } catch (t) {
              rug.log(t.toString(), "Error parsing compact ActivityRecord");
            }
          }
        }, {
          key: "primaryMode",
          value: function primaryMode(t) {
            var i = [0, 0, 0, 0, 0];var _iteratorNormalCompletion7 = true;
            var _didIteratorError7 = false;
            var _iteratorError7 = undefined;

            try {
              for (var _iterator7 = t[Symbol.iterator](), _step7; !(_iteratorNormalCompletion7 = (_step7 = _iterator7.next()).done); _iteratorNormalCompletion7 = true) {
                var _n2 = _step7.value;
                if (_n2.confidence === ActivityConfidence.high) switch (_n2.activity) {case ActivityType.stationary:
                    i[0] += 1;break;case ActivityType.walking:
                    i[1] += 1;break;case ActivityType.running:
                    i[2] += 1;break;case ActivityType.automotive:
                    i[3] += 1;break;case ActivityType.cycling:
                    i[4] += 1;break;case ActivityType.unknown:}
              }
            } catch (err) {
              _didIteratorError7 = true;
              _iteratorError7 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion7 && _iterator7.return) {
                  _iterator7.return();
                }
              } finally {
                if (_didIteratorError7) {
                  throw _iteratorError7;
                }
              }
            }

            var n = i.reduce(function (t, i) {
              return t + i;
            });if (0 === n) return ActivityType.unknown;var e = i.reduce(function (t, i, n, e) {
              return i > e[t] ? n : t;
            }, 0);switch (e) {case 0:
                return ActivityType.stationary;case 1:
                return ActivityType.walking;case 2:
                return ActivityType.running;case 3:
                return ActivityType.automotive;case 4:
                return ActivityType.cycling;default:
                return ActivityType.unknown;}
          }
        }]);

        function ActivityRecord(t, i, n, e, c, r, o, a) {
          _classCallCheck(this, ActivityRecord);

          this.stationary = t, this.walking = i, this.running = n, this.automotive = e, this.cycling = c, this.unknown = r, this.timestamp = o, this.confidence = a;
        }

        _createClass(ActivityRecord, [{
          key: "compact",
          value: function compact() {
            return { timestamp: this.timestamp, value: [this.stationary ? 1 : 0, this.walking ? 1 : 0, this.running ? 1 : 0, this.automotive ? 1 : 0, this.cycling ? 1 : 0, this.unknown ? 1 : 0], confidence: this.confidence };
          }
        }]);

        return ActivityRecord;
      }();

      exports.ActivityRecord = ActivityRecord;
    }, { "textile-rug": 57 }], 37: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug"),
          TripSummary_1 = require("./TripSummary"),
          DwellSummary_1 = require("./DwellSummary"),
          Motion_1 = require("./Motion"),
          luxon_1 = require("luxon");var StateType;!function (t) {
        t.place = "place", t.trip = "trip", t.unknown = "unknown";
      }(StateType = exports.StateType || (exports.StateType = {}));
      var State = function State(t) {
        _classCallCheck(this, State);

        this.type = t;
      };

      exports.State = State;
      var UnknownState = function (_State) {
        _inherits(UnknownState, _State);

        function UnknownState() {
          _classCallCheck(this, UnknownState);

          return _possibleConstructorReturn(this, (UnknownState.__proto__ || Object.getPrototypeOf(UnknownState)).call(this, StateType.unknown));
        }

        return UnknownState;
      }(State);

      exports.UnknownState = UnknownState;
      var PlaceState = function (_State2) {
        _inherits(PlaceState, _State2);

        function PlaceState(t, e, a) {
          var _this9;

          _classCallCheck(this, PlaceState);

          (_this9 = _possibleConstructorReturn(this, (PlaceState.__proto__ || Object.getPrototypeOf(PlaceState)).call(this, StateType.place)), _this9), _this9.started = t, _this9.at = e, _this9.tripSummary = a;return _this9;
        }

        return PlaceState;
      }(State);

      exports.PlaceState = PlaceState;
      var TripState = function (_State3) {
        _inherits(TripState, _State3);

        function TripState(t, e, a, s, i, r) {
          var _this10;

          _classCallCheck(this, TripState);

          (_this10 = _possibleConstructorReturn(this, (TripState.__proto__ || Object.getPrototypeOf(TripState)).call(this, StateType.trip)), _this10), _this10.started = t, _this10.from = e, _this10.dwellSummary = a, _this10.route = s, _this10.distance = i, _this10.activityRecords = r;return _this10;
        }

        return TripState;
      }(State);

      exports.TripState = TripState;
      var StateManager = function () {
        function StateManager(t) {
          _classCallCheck(this, StateManager);

          this.type = "base", this.state = t || new UnknownState();
        }

        _createClass(StateManager, [{
          key: "add",
          value: function add(t, e) {
            return !1;
          }
        }, {
          key: "duration",
          value: function duration(t) {
            if (this.state instanceof PlaceState || this.state instanceof TripState) return luxon_1.DateTime.fromISO(t).diff(luxon_1.DateTime.fromISO(this.state.started)).as("milliseconds");
          }
        }, {
          key: "association",
          value: function association() {
            return this.state instanceof PlaceState ? this.state.at : this.state instanceof TripState ? this.state.from : void 0;
          }
        }, {
          key: "handleMerge",
          value: function handleMerge(t, e) {
            this.state instanceof PlaceState && (this.state.tripSummary && (this.state.tripSummary.fromDwell && this.state.tripSummary.fromDwell.place === e && (this.state.tripSummary.fromDwell.place = t), this.state.tripSummary.from === e && (this.state.tripSummary.from = t), this.state.tripSummary.to === e && (this.state.tripSummary.to = t)), this.state.at === e && (this.state.at = t)), this.state instanceof TripState && (this.state.dwellSummary && this.state.dwellSummary.place === e && (this.state.dwellSummary.place = t), this.state.from === e && (this.state.from = t));
          }
        }, {
          key: "handleRemove",
          value: function handleRemove(t) {
            if (this.state instanceof PlaceState) {
              var e = this.state.tripSummary;e && (e.fromDwell && e.fromDwell.place === t && (e.fromDwell = void 0, this.state.tripSummary = e), e.from === t && (this.state.tripSummary = void 0), e.to === t && (this.state.tripSummary = void 0)), this.state.at === t && (this.state = new UnknownState());
            }this.state instanceof TripState && (this.state.dwellSummary && this.state.dwellSummary.place === t && (this.state.dwellSummary = void 0), this.state.from === t && (this.state = new UnknownState()));
          }
        }, {
          key: "publishChange",
          value: function publishChange() {
            this.state instanceof PlaceState && (this.state.tripSummary && this.publish("trips." + this.type + ".end", { association: [this.state.tripSummary.from, this.state.tripSummary.to].join("->"), timestamp: this.state.tripSummary.end, duration: this.state.tripSummary.duration }), this.publish("places." + this.type + ".start", { association: this.state.at, timestamp: this.state.started })), this.state instanceof TripState && (this.state.dwellSummary && this.publish("places." + this.type + ".end", { association: this.state.dwellSummary.place, timestamp: this.state.dwellSummary.end, duration: this.state.dwellSummary.duration }), this.publish("trips." + this.type + ".start", { association: this.state.from, timestamp: this.state.started }));
          }
        }, {
          key: "publishCurrent",
          value: function publishCurrent(t) {
            if (this.state instanceof PlaceState) {
              var e = { association: this.state.at, timestamp: t, duration: this.duration(t) };this.publish("places." + this.type + ".touch", e);
            }if (this.state instanceof TripState) {
              var _e5 = { association: this.state.from, timestamp: t, duration: this.duration(t) };this.publish("trips." + this.type + ".touch", _e5);
            }
          }
        }, {
          key: "publish",
          value: function publish(t, e) {
            rug.log(e, t);
          }
        }], [{
          key: "_fromJSON",
          value: function _fromJSON(t, e) {
            if (!e || !e.state) return new t();if ("place" === e.state.type) {
              return new t(new PlaceState(e.state.started, e.state.at, TripSummary_1.default.fromJSON(e.state.tripSummary)));
            }if ("trip" === e.state.type) {
              return new t(new TripState(e.state.started, e.state.from, DwellSummary_1.default.fromJSON(e.state.dwellSummary), (e.state.route || []).map(function (t) {
                return { timestamp: t.timestamp, location: t.location };
              }), e.state.distance, (e.state.activityRecords || []).map(function (t) {
                return Motion_1.ActivityRecord.fromJSON(t);
              }).filter(function (t) {
                return !!t;
              })));
            }return new t();
          }
        }]);

        return StateManager;
      }();

      exports.StateManager = StateManager;
    }, { "./DwellSummary": 34, "./Motion": 36, "./TripSummary": 39, "luxon": 22, "textile-rug": 57 }], 38: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var luxon_1 = require("luxon");
      var Summary = function () {
        _createClass(Summary, [{
          key: "duration",
          get: function get() {
            return luxon_1.DateTime.fromISO(this.end).diff(luxon_1.DateTime.fromISO(this.start)).as("milliseconds");
          }
        }]);

        function Summary(t, e) {
          _classCallCheck(this, Summary);

          this.start = t, this.end = e;
        }

        return Summary;
      }();

      exports.default = Summary;
    }, { "luxon": 22 }], 39: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug"),
          Summary_1 = require("./Summary"),
          DwellSummary_1 = require("./DwellSummary");
      var TripSummary = function (_Summary_1$default2) {
        _inherits(TripSummary, _Summary_1$default2);

        _createClass(TripSummary, null, [{
          key: "fromJSON",
          value: function fromJSON(r) {
            if (r) try {
              return new TripSummary(r.start, r.end, r.from, r.to, DwellSummary_1.default.fromJSON(r.fromDwell), r.distance, r.mode);
            } catch (r) {
              rug.log(r.toString(), "Error parsing TripSummary");
            }
          }
        }]);

        function TripSummary(r, e, t, m, u, a, i) {
          var _this11;

          _classCallCheck(this, TripSummary);

          (_this11 = _possibleConstructorReturn(this, (TripSummary.__proto__ || Object.getPrototypeOf(TripSummary)).call(this, r, e)), _this11), _this11.from = t, _this11.to = m, _this11.fromDwell = u, _this11.distance = a, _this11.mode = i;return _this11;
        }

        return TripSummary;
      }(Summary_1.default);

      exports.default = TripSummary;
    }, { "./DwellSummary": 34, "./Summary": 38, "textile-rug": 57 }], 40: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var VisitAction;!function (t) {
        var e = void 0;(i = e = t.Type || (t.Type = {})).arrive = "arrive", i.depart = "depart";var i;
      }(VisitAction = exports.VisitAction || (exports.VisitAction = {}));
    }, {}], 41: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var DwellSummary_1 = require("./DwellSummary"),
          TripSummary_1 = require("./TripSummary"),
          VisitAction_1 = require("./VisitAction"),
          StateManager_1 = require("./StateManager"),
          luxon_1 = require("luxon"),
          rug = require("textile-rug");
      var Manager = function (_StateManager_1$State2) {
        _inherits(Manager, _StateManager_1$State2);

        function Manager() {
          var _this12;

          _classCallCheck(this, Manager);

          (_this12 = _possibleConstructorReturn(this, (Manager.__proto__ || Object.getPrototypeOf(Manager)).apply(this, arguments)), _this12), _this12.type = "wifi";return _this12;
        }

        _createClass(Manager, [{
          key: "add",
          value: function add(t, e) {
            switch (t.action.type) {case VisitAction_1.VisitAction.Type.arrive:
                if (this.state instanceof StateManager_1.PlaceState && this.state.at === e) return !1;if (!t.action.arrivalTime) return !1;if (this.state instanceof StateManager_1.TripState) {
                  var i = new TripSummary_1.default(this.state.started, t.action.arrivalTime, this.state.from, e, this.state.dwellSummary);this.state = new StateManager_1.PlaceState(t.action.arrivalTime, e, i), this.publish("trips.wifi.summary", i);break;
                }this.state = new StateManager_1.PlaceState(t.action.arrivalTime, e);break;case VisitAction_1.VisitAction.Type.depart:
                if (this.state instanceof StateManager_1.TripState && this.state.from === e) return !1;if (!t.action.departureTime) return !1;if (this.state instanceof StateManager_1.PlaceState && this.state.at === e) {
                  var _i2 = new DwellSummary_1.default(this.state.started, t.action.departureTime, this.state.at);this.state = new StateManager_1.TripState(t.action.departureTime, e, _i2), this.publish("places.wifi.summary", _i2);break;
                }this.state = new StateManager_1.TripState(t.action.departureTime, e);}return this.publishChange(), !0;
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(t) {
            try {
              return StateManager_1.StateManager._fromJSON(Manager, t);
            } catch (t) {
              return rug.log(t.toString(), "Error parsing WiFi.Manager"), new Manager();
            }
          }
        }]);

        return Manager;
      }(StateManager_1.StateManager);

      exports.Manager = Manager;
      var Visits = function () {
        function Visits(t) {
          _classCallCheck(this, Visits);

          this.records = t;
        }

        _createClass(Visits, [{
          key: "update",
          value: function update(t) {
            return this.detectedPair = void 0, t ? this.records ? this.records.latest.bssid !== t.bssid ? (Visits.areSimilarSSID(this.records.latest.ssid, t.ssid) && luxon_1.DateTime.fromISO(t.timestamp).diff(luxon_1.DateTime.fromISO(this.records.latest.timestamp)).as("seconds") < Visits.maxPairInterval && (this.detectedPair = { first: this.records.latest, second: t }), this.arrive(t)) : void (this.records = { latest: t, arrival: this.records.arrival }) : this.arrive(t) : this.depart();
          }
        }, {
          key: "arrive",
          value: function arrive(t) {
            return this.records = { latest: t, arrival: t }, { action: { type: VisitAction_1.VisitAction.Type.arrive, arrivalTime: t.timestamp }, bssid: t.bssid, ssid: t.ssid };
          }
        }, {
          key: "depart",
          value: function depart() {
            if (!this.records) return;var t = { action: { type: VisitAction_1.VisitAction.Type.depart, arrivalTime: this.records.arrival.timestamp, departureTime: this.records.latest.timestamp }, bssid: this.records.arrival.bssid, ssid: this.records.arrival.ssid };return this.records = void 0, t;
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(t) {
            if (!t) return new Visits();try {
              return new Visits(t.records);
            } catch (t) {
              return rug.log(t, "Error parsing WiFi.Visits"), new Visits();
            }
          }
        }, {
          key: "areSimilarSSID",
          value: function areSimilarSSID(t, e) {
            return Visits.sanitizeSSID(t) === Visits.sanitizeSSID(e);
          }
        }, {
          key: "sanitizeSSID",
          value: function sanitizeSSID(t) {
            return t.replace(/guest|public|private|2.4ghz|2.4g|5ghz|5g/gi, "").toLowerCase().trim();
          }
        }]);

        return Visits;
      }();

      Visits.maxPairInterval = 1200, exports.Visits = Visits;
    }, { "./DwellSummary": 34, "./StateManager": 37, "./TripSummary": 39, "./VisitAction": 40, "luxon": 22, "textile-rug": 57 }], 42: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Places = require("./src/Places");exports.Places = Places;
    }, { "./src/Places": 43 }], 43: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var uuid = require("uuid/v4"),
          pubsub = require("pubsub-js"),
          geo = require("geolib"),
          rug = require("textile-rug"),
          textile_needlepoint_1 = require("textile-needlepoint"),
          luxon_1 = require("luxon");var SourceType;!function (e) {
        e.arrival = "arrival", e.departure = "departure", e.learned = "learned";
      }(SourceType = exports.SourceType || (exports.SourceType = {}));
      var Manager = function () {
        function Manager(e) {
          _classCallCheck(this, Manager);

          this.places = e;
        }

        _createClass(Manager, [{
          key: "add",
          value: function add(e, a) {
            var r = Manager.createPlace(e, a);if (!r) return;this.mergeChildren(r.updated), this.mergeNeighbors(r.updated), this.removeSatellites(r.updated);var t = this.getParent(r);var i = void 0;return t && (i = t.place.parent || t.place.id, r.parent = i, r.neighbor = i, r.neighborDistance = t.distance), this.places.push(r), this.recalculateNeighbors(), i || r.id;
          }
        }, {
          key: "find",
          value: function find(e) {
            return this.places.find(function (a) {
              return a.id === e;
            });
          }
        }, {
          key: "approximateNeighbors",
          value: function approximateNeighbors(e, a) {
            return this.places.filter(function (r) {
              return geo.getDistanceSimple(e.location, r.location) < a;
            });
          }
        }, {
          key: "getParent",
          value: function getParent(e) {
            var a = this.approximateNeighbors(e, Manager.NEARBY_THRESHOLD);var r = [];switch (e.source) {case SourceType.arrival:
                if ((r = Manager.distancesFrom(e, a, function (e) {
                  return e.source !== SourceType.arrival;
                }, Manager.ARRIVAL_PARENT_NONARRIVAL_THRESHOLD))[0]) return r[0];if ((r = Manager.distancesFrom(e, a, function (e) {
                  return e.source === SourceType.arrival;
                }, Manager.ARRIVAL_PARENT_ARRIVAL_THRESHOLD))[0]) return r[0];break;case SourceType.departure:case SourceType.learned:
                if ((r = Manager.distancesFrom(e, a, function (e) {
                  return e.source === SourceType.arrival;
                }, Manager.NONARRIVAL_PARENT_ARRIVAL_THRESHOLD))[0]) return r[0];if ((r = Manager.distancesFrom(e, a, function (e) {
                  return e.source !== SourceType.arrival;
                }, Manager.NONARRIVAL_PARENT_NONARRIVAL_THRESHOLD))[0]) return r[0];}
          }
        }, {
          key: "merge",
          value: function merge(e, a, r) {
            e.updated = r, e.lastSeen = Manager.maxDate(e.lastSeen, a.lastSeen), e.location = e.location === a.location ? e.location : Manager.weightedMean(e, a), e.count += a.count, e.mass += a.mass, e.neighbor = void 0, e.neighborDistance = void 0, e.source = e.source !== SourceType.arrival || a.source !== SourceType.arrival ? SourceType.learned : SourceType.arrival;var t = this.places.filter(function (e) {
              return e.parent === a.id;
            });var _iteratorNormalCompletion8 = true;
            var _didIteratorError8 = false;
            var _iteratorError8 = undefined;

            try {
              for (var _iterator8 = t[Symbol.iterator](), _step8; !(_iteratorNormalCompletion8 = (_step8 = _iterator8.next()).done); _iteratorNormalCompletion8 = true) {
                var _a2 = _step8.value;
                _a2.updated = r, _a2.parent = e.id, _a2.neighbor = void 0, _a2.neighborDistance = void 0;
              }
            } catch (err) {
              _didIteratorError8 = true;
              _iteratorError8 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion8 && _iterator8.return) {
                  _iterator8.return();
                }
              } finally {
                if (_didIteratorError8) {
                  throw _iteratorError8;
                }
              }
            }

            var i = this.places.filter(function (e) {
              return e.neighbor === a.id;
            });var _iteratorNormalCompletion9 = true;
            var _didIteratorError9 = false;
            var _iteratorError9 = undefined;

            try {
              for (var _iterator9 = i[Symbol.iterator](), _step9; !(_iteratorNormalCompletion9 = (_step9 = _iterator9.next()).done); _iteratorNormalCompletion9 = true) {
                var _e6 = _step9.value;
                _e6.neighbor = void 0, _e6.neighborDistance = void 0;
              }
            } catch (err) {
              _didIteratorError9 = true;
              _iteratorError9 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion9 && _iterator9.return) {
                  _iterator9.return();
                }
              } finally {
                if (_didIteratorError9) {
                  throw _iteratorError9;
                }
              }
            }

            pubsub.publishSync("places.merge", { updated: e.id, removed: a.id }), this.remove(a);
          }
        }, {
          key: "mergeChildren",
          value: function mergeChildren(e) {
            var a = this.places.filter(function (e) {
              return e.parent;
            });var _iteratorNormalCompletion10 = true;
            var _didIteratorError10 = false;
            var _iteratorError10 = undefined;

            try {
              for (var _iterator10 = a[Symbol.iterator](), _step10; !(_iteratorNormalCompletion10 = (_step10 = _iterator10.next()).done); _iteratorNormalCompletion10 = true) {
                var r = _step10.value;
                if (r.parent) {
                  var _a3 = this.find(r.parent);_a3 && Manager.mergeable(_a3, r) ? this.merge(_a3, r, e) : (r.parent = void 0, r.neighbor = void 0, r.neighborDistance = void 0);
                } else r.neighbor = void 0, r.neighborDistance = void 0;
              }
            } catch (err) {
              _didIteratorError10 = true;
              _iteratorError10 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion10 && _iterator10.return) {
                  _iterator10.return();
                }
              } finally {
                if (_didIteratorError10) {
                  throw _iteratorError10;
                }
              }
            }
          }
        }, {
          key: "mergeNeighbors",
          value: function mergeNeighbors(e) {
            var a = this.places.filter(function (e) {
              return e.neighbor && e.neighborDistance && e.neighborDistance < Manager.NEARBY_THRESHOLD;
            });var _iteratorNormalCompletion11 = true;
            var _didIteratorError11 = false;
            var _iteratorError11 = undefined;

            try {
              for (var _iterator11 = a[Symbol.iterator](), _step11; !(_iteratorNormalCompletion11 = (_step11 = _iterator11.next()).done); _iteratorNormalCompletion11 = true) {
                var r = _step11.value;
                if (r.neighbor) {
                  var _a4 = this.find(r.neighbor);_a4 && Manager.mergeable(_a4, r) && (_a4.mass > r.mass ? this.merge(_a4, r, e) : this.merge(r, _a4, e));
                }
              }
            } catch (err) {
              _didIteratorError11 = true;
              _iteratorError11 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion11 && _iterator11.return) {
                  _iterator11.return();
                }
              } finally {
                if (_didIteratorError11) {
                  throw _iteratorError11;
                }
              }
            }
          }
        }, {
          key: "recalculateNeighbors",
          value: function recalculateNeighbors() {
            var _this13 = this;

            var e = this.places.filter(function (e) {
              return !e.neighbor;
            });
            var _loop = function _loop(a) {
              var e = Manager.distancesFrom(a, _this13.places, function (e) {
                return e.id !== a.id;
              });e.length > 0 && (a.neighbor = e[0].place.id, a.neighborDistance = e[0].distance);
            };

            var _iteratorNormalCompletion12 = true;
            var _didIteratorError12 = false;
            var _iteratorError12 = undefined;

            try {
              for (var _iterator12 = e[Symbol.iterator](), _step12; !(_iteratorNormalCompletion12 = (_step12 = _iterator12.next()).done); _iteratorNormalCompletion12 = true) {
                var a = _step12.value;

                _loop(a);
              }
            } catch (err) {
              _didIteratorError12 = true;
              _iteratorError12 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion12 && _iterator12.return) {
                  _iterator12.return();
                }
              } finally {
                if (_didIteratorError12) {
                  throw _iteratorError12;
                }
              }
            }
          }
        }, {
          key: "remove",
          value: function remove(e) {
            var a = this.places.indexOf(e, 0);a > -1 && (this.places.splice(a, 1), pubsub.publishSync("places.remove", e.id));
          }
        }, {
          key: "removeSatellites",
          value: function removeSatellites(e) {
            var _this14 = this;

            if (this.places.length <= 1) return;var a = luxon_1.DateTime.fromISO(e),
                r = this.places.filter(function (e) {
              var r = a.diff(luxon_1.DateTime.fromISO(e.lastSeen)).as("seconds");return e.mass < Manager.STALE_SATELITTE_MASS_THRESHOLD && r > Manager.STALE_SATELITTE_AGE_THRESHOLD || e.source === SourceType.arrival && r > Manager.UNPAIRED_ARRIVAL_AGE_THRESHOLD;
            });
            var _loop2 = function _loop2(_a5) {
              var r = _this14.places.filter(function (e) {
                return e.neighbor === _a5.id;
              });var _iteratorNormalCompletion14 = true;
              var _didIteratorError14 = false;
              var _iteratorError14 = undefined;

              try {
                for (var _iterator14 = r[Symbol.iterator](), _step14; !(_iteratorNormalCompletion14 = (_step14 = _iterator14.next()).done); _iteratorNormalCompletion14 = true) {
                  var _a6 = _step14.value;
                  _a6.updated = e, _a6.parent = void 0, _a6.neighbor = void 0, _a6.neighborDistance = void 0;
                }
              } catch (err) {
                _didIteratorError14 = true;
                _iteratorError14 = err;
              } finally {
                try {
                  if (!_iteratorNormalCompletion14 && _iterator14.return) {
                    _iterator14.return();
                  }
                } finally {
                  if (_didIteratorError14) {
                    throw _iteratorError14;
                  }
                }
              }

              if (_a5.parent) {
                var _r = _this14.find(_a5.parent);if (_r) {
                  _this14.merge(_r, _a5, e);return "continue";
                }
              } else if (_a5.neighbor) {
                var _r2 = _this14.find(_a5.neighbor);if (_r2 && Manager.mergeable(_r2, _a5)) {
                  _this14.merge(_r2, _a5, e);return "continue";
                }
              }_this14.remove(_a5);
            };

            var _iteratorNormalCompletion13 = true;
            var _didIteratorError13 = false;
            var _iteratorError13 = undefined;

            try {
              for (var _iterator13 = r[Symbol.iterator](), _step13; !(_iteratorNormalCompletion13 = (_step13 = _iterator13.next()).done); _iteratorNormalCompletion13 = true) {
                var _a5 = _step13.value;

                var _ret2 = _loop2(_a5);

                if (_ret2 === "continue") continue;
              }
            } catch (err) {
              _didIteratorError13 = true;
              _iteratorError13 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion13 && _iterator13.return) {
                  _iterator13.return();
                }
              } finally {
                if (_didIteratorError13) {
                  throw _iteratorError13;
                }
              }
            }
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(e) {
            if (!e || !e.places) return new Manager([]);try {
              return new Manager(e.places);
            } catch (e) {
              return rug.log(e.toString(), "Error parsing Places.Manager"), new Manager([]);
            }
          }
        }, {
          key: "createPlace",
          value: function createPlace(e, a) {
            var r = uuid(),
                t = e.action.arrivalTime || luxon_1.DateTime.local().toISO(),
                i = e.action.departureTime || luxon_1.DateTime.local().toISO();switch (e.action.type) {case textile_needlepoint_1.VisitAction.Type.arrive:
                return { id: r, created: t, updated: a || t, lastSeen: t, count: 1, mass: Manager.createMass(t, t), location: e.location, source: SourceType.arrival };case textile_needlepoint_1.VisitAction.Type.depart:
                return { id: r, created: t, updated: a || i, lastSeen: i, count: 1, mass: Manager.createMass(t, i), location: e.location, source: SourceType.departure };default:
                return;}
          }
        }, {
          key: "createMass",
          value: function createMass(e, a) {
            var r = luxon_1.DateTime.fromISO(a).diff(luxon_1.DateTime.fromISO(e)).as("minutes");return r <= 0 ? 1 : Math.ceil(r * Manager.MASS_PER_MINUTE);
          }
        }, {
          key: "weightedMean",
          value: function weightedMean(e, a) {
            var r = e.mass + a.mass;return { timestamp: Manager.maxDate(e.lastSeen, a.lastSeen), latitude: (e.location.latitude * e.mass + a.location.latitude * a.mass) / r, longitude: (e.location.longitude * e.mass + a.location.longitude * a.mass) / r, horizontalAccuracy: (e.location.horizontalAccuracy + a.location.horizontalAccuracy) / 2, verticalAccuracy: e.location.verticalAccuracy };
          }
        }, {
          key: "mergeable",
          value: function mergeable(e, a) {
            var r = geo.getDistance(e.location, a.location);return e.source === SourceType.arrival && a.source === SourceType.arrival && r < Manager.MERGEABLE_THRESHOLD_TWO_ARRIVALS || (e.source === SourceType.arrival || a.source === SourceType.arrival) && r < Manager.MERGEABLE_THRESHOLD_ONE_ARRIVAL || r < Manager.MERGEABLE_THRESHOLD_ZERO_ARRIVAL;
          }
        }, {
          key: "distancesFrom",
          value: function distancesFrom(e, a) {
            var r = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : function () {
              return !0;
            };
            var t = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : 1 / 0;
            return a.filter(r).map(function (a) {
              return { place: a, distance: geo.getDistance(e.location, a.location) };
            }).filter(function (e) {
              return e.distance < t;
            }).sort(function (e, a) {
              return e.distance - a.distance;
            });
          }
        }, {
          key: "maxDate",
          value: function maxDate(e, a) {
            var r = luxon_1.DateTime.max(luxon_1.DateTime.fromISO(e), luxon_1.DateTime.fromISO(a));return r ? r.toISO() : e;
          }
        }]);

        return Manager;
      }();

      Manager.MASS_PER_MINUTE = .2, Manager.NEARBY_THRESHOLD = 250, Manager.ARRIVAL_PARENT_NONARRIVAL_THRESHOLD = 75, Manager.ARRIVAL_PARENT_ARRIVAL_THRESHOLD = 50, Manager.NONARRIVAL_PARENT_NONARRIVAL_THRESHOLD = 50, Manager.NONARRIVAL_PARENT_ARRIVAL_THRESHOLD = 175, Manager.MERGEABLE_THRESHOLD_ZERO_ARRIVAL = 50, Manager.MERGEABLE_THRESHOLD_ONE_ARRIVAL = 100, Manager.MERGEABLE_THRESHOLD_TWO_ARRIVALS = 50, Manager.STALE_SATELITTE_AGE_THRESHOLD = 604800, Manager.STALE_SATELITTE_MASS_THRESHOLD = 7.5, Manager.UNPAIRED_ARRIVAL_AGE_THRESHOLD = 129600, exports.Manager = Manager;
    }, { "geolib": 21, "luxon": 22, "pubsub-js": 24, "textile-needlepoint": 44, "textile-rug": 55, "uuid/v4": 75 }], 44: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var GPS = require("./src/GPS");exports.GPS = GPS;var WiFi = require("./src/WiFi");exports.WiFi = WiFi;var Motion = require("./src/Motion");exports.Motion = Motion;var VisitAction_1 = require("./src/VisitAction");exports.VisitAction = VisitAction_1.VisitAction;var StateManager_1 = require("./src/StateManager");exports.State = StateManager_1.State, exports.StateType = StateManager_1.StateType, exports.PlaceState = StateManager_1.PlaceState, exports.TripState = StateManager_1.TripState, exports.UnknownState = StateManager_1.UnknownState;var DwellSummary_1 = require("./src/DwellSummary");exports.DwellSummary = DwellSummary_1.default;var TripSummary_1 = require("./src/TripSummary");exports.TripSummary = TripSummary_1.default;
    }, { "./src/DwellSummary": 45, "./src/GPS": 46, "./src/Motion": 47, "./src/StateManager": 48, "./src/TripSummary": 50, "./src/VisitAction": 51, "./src/WiFi": 52 }], 45: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug"),
          Summary_1 = require("./Summary");
      var DwellSummary = function (_Summary_1$default3) {
        _inherits(DwellSummary, _Summary_1$default3);

        _createClass(DwellSummary, null, [{
          key: "fromJSON",
          value: function fromJSON(r) {
            if (r) try {
              return new DwellSummary(r.start, r.end, r.place);
            } catch (r) {
              rug.log(r.toString(), "Error parsing DwellSummary");
            }
          }
        }]);

        function DwellSummary(r, e, t) {
          var _this15;

          _classCallCheck(this, DwellSummary);

          (_this15 = _possibleConstructorReturn(this, (DwellSummary.__proto__ || Object.getPrototypeOf(DwellSummary)).call(this, r, e)), _this15), _this15.place = t;return _this15;
        }

        return DwellSummary;
      }(Summary_1.default);

      exports.default = DwellSummary;
    }, { "./Summary": 49, "textile-rug": 53 }], 46: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var geo = require("geolib"),
          rug = require("textile-rug"),
          DwellSummary_1 = require("./DwellSummary"),
          TripSummary_1 = require("./TripSummary"),
          VisitAction_1 = require("./VisitAction"),
          Motion_1 = require("./Motion"),
          StateManager_1 = require("./StateManager"),
          luxon_1 = require("luxon");
      var Manager = function (_StateManager_1$State3) {
        _inherits(Manager, _StateManager_1$State3);

        function Manager() {
          var _this16;

          _classCallCheck(this, Manager);

          (_this16 = _possibleConstructorReturn(this, (Manager.__proto__ || Object.getPrototypeOf(Manager)).apply(this, arguments)), _this16), _this16.type = "gps";return _this16;
        }

        _createClass(Manager, [{
          key: "add",
          value: function add(t, e) {
            switch (t.action.type) {case VisitAction_1.VisitAction.Type.arrive:
                if (this.state instanceof StateManager_1.PlaceState && this.state.at === e) return !1;if (!t.action.arrivalTime) return !1;if (this.state instanceof StateManager_1.TripState) {
                  var _a7 = { timestamp: t.action.arrivalTime, location: t.location };this.updateTrip(_a7);var i = new TripSummary_1.default(this.state.started, t.action.arrivalTime, this.state.from, e, this.state.dwellSummary, this.state.distance, Motion_1.ActivityRecord.primaryMode(this.state.activityRecords || []));this.state = new StateManager_1.PlaceState(t.action.arrivalTime, e, i), this.publish("trips.gps.summary", i);break;
                }this.state = new StateManager_1.PlaceState(t.action.arrivalTime, e);break;case VisitAction_1.VisitAction.Type.depart:
                if (this.state instanceof StateManager_1.TripState && this.state.from === e) return !1;if (!t.action.departureTime) return !1;var a = { timestamp: t.action.departureTime, location: t.location };if (this.state instanceof StateManager_1.PlaceState && this.state.at === e) {
                  var _i3 = new DwellSummary_1.default(this.state.started, t.action.departureTime, this.state.at);this.state = new StateManager_1.TripState(t.action.departureTime, e, _i3, [a], 0, []), this.publish("places.gps.summary", _i3);break;
                }this.state = new StateManager_1.TripState(t.action.departureTime, e, void 0, [a], 0, []);}return this.publishChange(), !0;
          }
        }, {
          key: "updateTrip",
          value: function updateTrip(t, e) {
            if (this.state instanceof StateManager_1.TripState) {
              if (this.state.route || (this.state.route = []), this.state.route.length > 0) {
                var _e7 = this.state.route[this.state.route.length - 1];this.state.distance || (this.state.distance = 0), this.state.distance += geo.getDistance(_e7.location, t.location);
              }this.state.route.push(t), e = e || [], this.state.activityRecords || (this.state.activityRecords = []);var _iteratorNormalCompletion15 = true;
              var _didIteratorError15 = false;
              var _iteratorError15 = undefined;

              try {
                for (var _iterator15 = e[Symbol.iterator](), _step15; !(_iteratorNormalCompletion15 = (_step15 = _iterator15.next()).done); _iteratorNormalCompletion15 = true) {
                  var _t7 = _step15.value;
                  this.state.activityRecords.push(_t7);
                }
              } catch (err) {
                _didIteratorError15 = true;
                _iteratorError15 = err;
              } finally {
                try {
                  if (!_iteratorNormalCompletion15 && _iterator15.return) {
                    _iterator15.return();
                  }
                } finally {
                  if (_didIteratorError15) {
                    throw _iteratorError15;
                  }
                }
              }

              this.publish("trips.gps.waypoint", { route: this.state.route, distance: this.state.started, duration: this.duration(luxon_1.DateTime.local().toISO()), mode: Motion_1.ActivityRecord.primaryMode(this.state.activityRecords) });
            }
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(t) {
            try {
              return StateManager_1.StateManager._fromJSON(Manager, t);
            } catch (t) {
              return rug.log(t.toString(), "Error parsing GPS.Manager"), new Manager();
            }
          }
        }]);

        return Manager;
      }(StateManager_1.StateManager);

      exports.Manager = Manager;
    }, { "./DwellSummary": 45, "./Motion": 47, "./StateManager": 48, "./TripSummary": 50, "./VisitAction": 51, "geolib": 21, "luxon": 22, "textile-rug": 53 }], 47: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug");var ActivityType;!function (t) {
        t.unknown = "unknown", t.stationary = "stationary", t.walking = "walking", t.running = "running", t.automotive = "automotive", t.cycling = "cycling";
      }(ActivityType = exports.ActivityType || (exports.ActivityType = {}));var ActivityConfidence;!function (t) {
        t[t.low = 0] = "low", t[t.medium = 1] = "medium", t[t.high = 2] = "high";
      }(ActivityConfidence = exports.ActivityConfidence || (exports.ActivityConfidence = {}));
      var ActivityRecord = function () {
        _createClass(ActivityRecord, [{
          key: "activity",
          get: function get() {
            return this.walking ? ActivityType.walking : this.running ? ActivityType.running : this.cycling ? ActivityType.cycling : this.automotive ? ActivityType.automotive : this.stationary ? ActivityType.stationary : ActivityType.unknown;
          }
        }, {
          key: "hasKnownType",
          get: function get() {
            return !this.unknown && (this.stationary || this.walking || this.running || this.automotive || this.cycling);
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(t) {
            if (t) try {
              return new ActivityRecord(t.stationary, t.walking, t.running, t.automotive, t.cycling, t.unknown, t.timestamp, t.confidence);
            } catch (t) {
              rug.log(t.toString(), "Error parsing ActivityRecord");
            }
          }
        }, {
          key: "fromCompactJSON",
          value: function fromCompactJSON(t) {
            if (t) try {
              return new ActivityRecord(1 === t.value[0], 1 === t.value[1], 1 === t.value[2], 1 === t.value[3], 1 === t.value[4], 1 === t.value[5], t.timestamp, t.confidence);
            } catch (t) {
              rug.log(t.toString(), "Error parsing compact ActivityRecord");
            }
          }
        }, {
          key: "primaryMode",
          value: function primaryMode(t) {
            var i = [0, 0, 0, 0, 0];var _iteratorNormalCompletion16 = true;
            var _didIteratorError16 = false;
            var _iteratorError16 = undefined;

            try {
              for (var _iterator16 = t[Symbol.iterator](), _step16; !(_iteratorNormalCompletion16 = (_step16 = _iterator16.next()).done); _iteratorNormalCompletion16 = true) {
                var _n3 = _step16.value;
                if (_n3.confidence === ActivityConfidence.high) switch (_n3.activity) {case ActivityType.stationary:
                    i[0] += 1;break;case ActivityType.walking:
                    i[1] += 1;break;case ActivityType.running:
                    i[2] += 1;break;case ActivityType.automotive:
                    i[3] += 1;break;case ActivityType.cycling:
                    i[4] += 1;break;case ActivityType.unknown:}
              }
            } catch (err) {
              _didIteratorError16 = true;
              _iteratorError16 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion16 && _iterator16.return) {
                  _iterator16.return();
                }
              } finally {
                if (_didIteratorError16) {
                  throw _iteratorError16;
                }
              }
            }

            var n = i.reduce(function (t, i) {
              return t + i;
            });if (0 === n) return ActivityType.unknown;var e = i.reduce(function (t, i, n, e) {
              return i > e[t] ? n : t;
            }, 0);switch (e) {case 0:
                return ActivityType.stationary;case 1:
                return ActivityType.walking;case 2:
                return ActivityType.running;case 3:
                return ActivityType.automotive;case 4:
                return ActivityType.cycling;default:
                return ActivityType.unknown;}
          }
        }]);

        function ActivityRecord(t, i, n, e, c, r, o, a) {
          _classCallCheck(this, ActivityRecord);

          this.stationary = t, this.walking = i, this.running = n, this.automotive = e, this.cycling = c, this.unknown = r, this.timestamp = o, this.confidence = a;
        }

        _createClass(ActivityRecord, [{
          key: "compact",
          value: function compact() {
            return { timestamp: this.timestamp, value: [this.stationary ? 1 : 0, this.walking ? 1 : 0, this.running ? 1 : 0, this.automotive ? 1 : 0, this.cycling ? 1 : 0, this.unknown ? 1 : 0], confidence: this.confidence };
          }
        }]);

        return ActivityRecord;
      }();

      exports.ActivityRecord = ActivityRecord;
    }, { "textile-rug": 53 }], 48: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug"),
          TripSummary_1 = require("./TripSummary"),
          DwellSummary_1 = require("./DwellSummary"),
          Motion_1 = require("./Motion"),
          luxon_1 = require("luxon");var StateType;!function (t) {
        t.place = "place", t.trip = "trip", t.unknown = "unknown";
      }(StateType = exports.StateType || (exports.StateType = {}));
      var State = function State(t) {
        _classCallCheck(this, State);

        this.type = t;
      };

      exports.State = State;
      var UnknownState = function (_State4) {
        _inherits(UnknownState, _State4);

        function UnknownState() {
          _classCallCheck(this, UnknownState);

          return _possibleConstructorReturn(this, (UnknownState.__proto__ || Object.getPrototypeOf(UnknownState)).call(this, StateType.unknown));
        }

        return UnknownState;
      }(State);

      exports.UnknownState = UnknownState;
      var PlaceState = function (_State5) {
        _inherits(PlaceState, _State5);

        function PlaceState(t, e, a) {
          var _this18;

          _classCallCheck(this, PlaceState);

          (_this18 = _possibleConstructorReturn(this, (PlaceState.__proto__ || Object.getPrototypeOf(PlaceState)).call(this, StateType.place)), _this18), _this18.started = t, _this18.at = e, _this18.tripSummary = a;return _this18;
        }

        return PlaceState;
      }(State);

      exports.PlaceState = PlaceState;
      var TripState = function (_State6) {
        _inherits(TripState, _State6);

        function TripState(t, e, a, s, i, r) {
          var _this19;

          _classCallCheck(this, TripState);

          (_this19 = _possibleConstructorReturn(this, (TripState.__proto__ || Object.getPrototypeOf(TripState)).call(this, StateType.trip)), _this19), _this19.started = t, _this19.from = e, _this19.dwellSummary = a, _this19.route = s, _this19.distance = i, _this19.activityRecords = r;return _this19;
        }

        return TripState;
      }(State);

      exports.TripState = TripState;
      var StateManager = function () {
        function StateManager(t) {
          _classCallCheck(this, StateManager);

          this.type = "base", this.state = t || new UnknownState();
        }

        _createClass(StateManager, [{
          key: "add",
          value: function add(t, e) {
            return !1;
          }
        }, {
          key: "duration",
          value: function duration(t) {
            if (this.state instanceof PlaceState || this.state instanceof TripState) return luxon_1.DateTime.fromISO(t).diff(luxon_1.DateTime.fromISO(this.state.started)).as("milliseconds");
          }
        }, {
          key: "association",
          value: function association() {
            return this.state instanceof PlaceState ? this.state.at : this.state instanceof TripState ? this.state.from : void 0;
          }
        }, {
          key: "handleMerge",
          value: function handleMerge(t, e) {
            this.state instanceof PlaceState && (this.state.tripSummary && (this.state.tripSummary.fromDwell && this.state.tripSummary.fromDwell.place === e && (this.state.tripSummary.fromDwell.place = t), this.state.tripSummary.from === e && (this.state.tripSummary.from = t), this.state.tripSummary.to === e && (this.state.tripSummary.to = t)), this.state.at === e && (this.state.at = t)), this.state instanceof TripState && (this.state.dwellSummary && this.state.dwellSummary.place === e && (this.state.dwellSummary.place = t), this.state.from === e && (this.state.from = t));
          }
        }, {
          key: "handleRemove",
          value: function handleRemove(t) {
            if (this.state instanceof PlaceState) {
              var e = this.state.tripSummary;e && (e.fromDwell && e.fromDwell.place === t && (e.fromDwell = void 0, this.state.tripSummary = e), e.from === t && (this.state.tripSummary = void 0), e.to === t && (this.state.tripSummary = void 0)), this.state.at === t && (this.state = new UnknownState());
            }this.state instanceof TripState && (this.state.dwellSummary && this.state.dwellSummary.place === t && (this.state.dwellSummary = void 0), this.state.from === t && (this.state = new UnknownState()));
          }
        }, {
          key: "publishChange",
          value: function publishChange() {
            this.state instanceof PlaceState && (this.state.tripSummary && this.publish("trips." + this.type + ".end", { association: [this.state.tripSummary.from, this.state.tripSummary.to].join("->"), timestamp: this.state.tripSummary.end, duration: this.state.tripSummary.duration }), this.publish("places." + this.type + ".start", { association: this.state.at, timestamp: this.state.started })), this.state instanceof TripState && (this.state.dwellSummary && this.publish("places." + this.type + ".end", { association: this.state.dwellSummary.place, timestamp: this.state.dwellSummary.end, duration: this.state.dwellSummary.duration }), this.publish("trips." + this.type + ".start", { association: this.state.from, timestamp: this.state.started }));
          }
        }, {
          key: "publishCurrent",
          value: function publishCurrent(t) {
            if (this.state instanceof PlaceState) {
              var e = { association: this.state.at, timestamp: t, duration: this.duration(t) };this.publish("places." + this.type + ".touch", e);
            }if (this.state instanceof TripState) {
              var _e8 = { association: this.state.from, timestamp: t, duration: this.duration(t) };this.publish("trips." + this.type + ".touch", _e8);
            }
          }
        }, {
          key: "publish",
          value: function publish(t, e) {
            rug.log(e, t);
          }
        }], [{
          key: "_fromJSON",
          value: function _fromJSON(t, e) {
            if (!e || !e.state) return new t();if ("place" === e.state.type) {
              return new t(new PlaceState(e.state.started, e.state.at, TripSummary_1.default.fromJSON(e.state.tripSummary)));
            }if ("trip" === e.state.type) {
              return new t(new TripState(e.state.started, e.state.from, DwellSummary_1.default.fromJSON(e.state.dwellSummary), (e.state.route || []).map(function (t) {
                return { timestamp: t.timestamp, location: t.location };
              }), e.state.distance, (e.state.activityRecords || []).map(function (t) {
                return Motion_1.ActivityRecord.fromJSON(t);
              }).filter(function (t) {
                return !!t;
              })));
            }return new t();
          }
        }]);

        return StateManager;
      }();

      exports.StateManager = StateManager;
    }, { "./DwellSummary": 45, "./Motion": 47, "./TripSummary": 50, "luxon": 22, "textile-rug": 53 }], 49: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var luxon_1 = require("luxon");
      var Summary = function () {
        _createClass(Summary, [{
          key: "duration",
          get: function get() {
            return luxon_1.DateTime.fromISO(this.end).diff(luxon_1.DateTime.fromISO(this.start)).as("milliseconds");
          }
        }]);

        function Summary(t, e) {
          _classCallCheck(this, Summary);

          this.start = t, this.end = e;
        }

        return Summary;
      }();

      exports.default = Summary;
    }, { "luxon": 22 }], 50: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug"),
          Summary_1 = require("./Summary"),
          DwellSummary_1 = require("./DwellSummary");
      var TripSummary = function (_Summary_1$default4) {
        _inherits(TripSummary, _Summary_1$default4);

        _createClass(TripSummary, null, [{
          key: "fromJSON",
          value: function fromJSON(r) {
            if (r) try {
              return new TripSummary(r.start, r.end, r.from, r.to, DwellSummary_1.default.fromJSON(r.fromDwell), r.distance, r.mode);
            } catch (r) {
              rug.log(r.toString(), "Error parsing TripSummary");
            }
          }
        }]);

        function TripSummary(r, e, t, m, u, a, i) {
          var _this20;

          _classCallCheck(this, TripSummary);

          (_this20 = _possibleConstructorReturn(this, (TripSummary.__proto__ || Object.getPrototypeOf(TripSummary)).call(this, r, e)), _this20), _this20.from = t, _this20.to = m, _this20.fromDwell = u, _this20.distance = a, _this20.mode = i;return _this20;
        }

        return TripSummary;
      }(Summary_1.default);

      exports.default = TripSummary;
    }, { "./DwellSummary": 45, "./Summary": 49, "textile-rug": 53 }], 51: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var VisitAction;!function (t) {
        var e = void 0;(i = e = t.Type || (t.Type = {})).arrive = "arrive", i.depart = "depart";var i;
      }(VisitAction = exports.VisitAction || (exports.VisitAction = {}));
    }, {}], 52: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var DwellSummary_1 = require("./DwellSummary"),
          TripSummary_1 = require("./TripSummary"),
          VisitAction_1 = require("./VisitAction"),
          StateManager_1 = require("./StateManager"),
          luxon_1 = require("luxon"),
          rug = require("textile-rug");
      var Manager = function (_StateManager_1$State4) {
        _inherits(Manager, _StateManager_1$State4);

        function Manager() {
          var _this21;

          _classCallCheck(this, Manager);

          (_this21 = _possibleConstructorReturn(this, (Manager.__proto__ || Object.getPrototypeOf(Manager)).apply(this, arguments)), _this21), _this21.type = "wifi";return _this21;
        }

        _createClass(Manager, [{
          key: "add",
          value: function add(t, e) {
            switch (t.action.type) {case VisitAction_1.VisitAction.Type.arrive:
                if (this.state instanceof StateManager_1.PlaceState && this.state.at === e) return !1;if (!t.action.arrivalTime) return !1;if (this.state instanceof StateManager_1.TripState) {
                  var i = new TripSummary_1.default(this.state.started, t.action.arrivalTime, this.state.from, e, this.state.dwellSummary);this.state = new StateManager_1.PlaceState(t.action.arrivalTime, e, i), this.publish("trips.wifi.summary", i);break;
                }this.state = new StateManager_1.PlaceState(t.action.arrivalTime, e);break;case VisitAction_1.VisitAction.Type.depart:
                if (this.state instanceof StateManager_1.TripState && this.state.from === e) return !1;if (!t.action.departureTime) return !1;if (this.state instanceof StateManager_1.PlaceState && this.state.at === e) {
                  var _i4 = new DwellSummary_1.default(this.state.started, t.action.departureTime, this.state.at);this.state = new StateManager_1.TripState(t.action.departureTime, e, _i4), this.publish("places.wifi.summary", _i4);break;
                }this.state = new StateManager_1.TripState(t.action.departureTime, e);}return this.publishChange(), !0;
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(t) {
            try {
              return StateManager_1.StateManager._fromJSON(Manager, t);
            } catch (t) {
              return rug.log(t.toString(), "Error parsing WiFi.Manager"), new Manager();
            }
          }
        }]);

        return Manager;
      }(StateManager_1.StateManager);

      exports.Manager = Manager;
      var Visits = function () {
        function Visits(t) {
          _classCallCheck(this, Visits);

          this.records = t;
        }

        _createClass(Visits, [{
          key: "update",
          value: function update(t) {
            return this.detectedPair = void 0, t ? this.records ? this.records.latest.bssid !== t.bssid ? (Visits.areSimilarSSID(this.records.latest.ssid, t.ssid) && luxon_1.DateTime.fromISO(t.timestamp).diff(luxon_1.DateTime.fromISO(this.records.latest.timestamp)).as("seconds") < Visits.maxPairInterval && (this.detectedPair = { first: this.records.latest, second: t }), this.arrive(t)) : void (this.records = { latest: t, arrival: this.records.arrival }) : this.arrive(t) : this.depart();
          }
        }, {
          key: "arrive",
          value: function arrive(t) {
            return this.records = { latest: t, arrival: t }, { action: { type: VisitAction_1.VisitAction.Type.arrive, arrivalTime: t.timestamp }, bssid: t.bssid, ssid: t.ssid };
          }
        }, {
          key: "depart",
          value: function depart() {
            if (!this.records) return;var t = { action: { type: VisitAction_1.VisitAction.Type.depart, arrivalTime: this.records.arrival.timestamp, departureTime: this.records.latest.timestamp }, bssid: this.records.arrival.bssid, ssid: this.records.arrival.ssid };return this.records = void 0, t;
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(t) {
            if (!t) return new Visits();try {
              return new Visits(t.records);
            } catch (t) {
              return rug.log(t, "Error parsing WiFi.Visits"), new Visits();
            }
          }
        }, {
          key: "areSimilarSSID",
          value: function areSimilarSSID(t, e) {
            return Visits.sanitizeSSID(t) === Visits.sanitizeSSID(e);
          }
        }, {
          key: "sanitizeSSID",
          value: function sanitizeSSID(t) {
            return t.replace(/guest|public|private|2.4ghz|2.4g|5ghz|5g/gi, "").toLowerCase().trim();
          }
        }]);

        return Visits;
      }();

      Visits.maxPairInterval = 1200, exports.Visits = Visits;
    }, { "./DwellSummary": 45, "./StateManager": 48, "./TripSummary": 50, "./VisitAction": 51, "luxon": 22, "textile-rug": 53 }], 53: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var log_1 = require("./src/log");exports.log = log_1.default;
    }, { "./src/log": 54 }], 54: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });function _log(t, o) {
        var e = (o = o ? o + ": " : "") + toString(t);"function" == typeof log ? log(e) : console.log(e);
      }exports.default = _log;function toString(t) {
        return "object" == (typeof t === "undefined" ? "undefined" : _typeof2(t)) ? JSON.stringify(t, null, 2) : t.toString();
      }
    }, {}], 55: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var log_1 = require("./src/log");exports.log = log_1.default;
    }, { "./src/log": 56 }], 56: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });function _log(t, o) {
        o = o ? o + ": " : "", "function" == typeof log ? log(o + toString(t)) : console.log(o + toString(t));
      }exports.default = _log;function toString(t) {
        return "object" == (typeof t === "undefined" ? "undefined" : _typeof2(t)) ? JSON.stringify(t) : t.toString();
      }
    }, {}], 57: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var log_1 = require("./src/log");exports.log = log_1.default;
    }, { "./src/log": 58 }], 58: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });function _log(t, o) {
        var e = (o = o ? o + ": " : "") + toString(t);"function" == typeof log ? log(e) : console.log(e);
      }exports.default = _log;function toString(t) {
        return "object" == (typeof t === "undefined" ? "undefined" : _typeof2(t)) ? JSON.stringify(t, null, 2) : t.toString();
      }
    }, {}], 59: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Tags = require("./src/Tags");exports.Tags = Tags;
    }, { "./src/Tags": 60 }], 60: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Manager = function () {
        function t(t) {
          this.tags = t;
        }return t.prototype.add = function (t, e, n, i, r, a, o) {
          var s = { association: t, associatedValue: r || i, created: e, description: a || "", rank: o || 0, unique: n, text: i };!0 === n ? this.removeByIndex(this.tags.map(function (t, e) {
            return t.associatedValue !== s.associatedValue ? -1 : e;
          }).filter(function (t) {
            return t >= 0;
          })) : this.removeByIndex(this.tags.map(function (t, e) {
            return t.associatedValue === s.associatedValue && !0 === t.unique ? e : -1;
          }).filter(function (t) {
            return t >= 0;
          })), this.tags.push(s);
        }, t.prototype.exists = function (t, e) {
          var n = this.tags.filter(function (e) {
            return e.associatedValue === t;
          });return void 0 !== e && (n = n.filter(function (t) {
            return t.association === e;
          })), n.length > 0;
        }, t.prototype.get = function (t) {
          return this.tags.filter(function (e) {
            return e.association === t;
          });
        }, t.prototype.merge = function (t, e) {
          for (var n = this.tags.filter(function (t) {
            return t.association === e;
          }), i = this.tags.filter(function (e) {
            return e.association === t;
          }).map(function (t) {
            return t.associatedValue;
          }), r = 0, a = n; r < a.length; r++) {
            var o = a[r];i.indexOf(o.associatedValue) > -1 ? this.removeTag(o) : o.association = t;
          }
        }, t.prototype.remove = function (t) {
          for (var e = 0, n = this.tags.filter(function (e) {
            return e.association === t;
          }); e < n.length; e++) {
            var i = n[e];this.removeTag(i);
          }
        }, t.prototype.removeByIndex = function (t) {
          for (var e = t.sort(function (t, e) {
            return t - e;
          }).length - 1; e >= 0; e--) {
            this.tags.splice(t[e], 1);
          }
        }, t.prototype.removeTag = function (t) {
          var e = this.tags.indexOf(t);e > -1 && this.tags.splice(e, 1);
        }, t;
      }();exports.Manager = Manager;
    }, {}], 61: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Transitions = require("./src/Transitions");exports.Transitions = Transitions;
    }, { "./src/Transitions": 62 }], 62: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          luxon_1 = require("luxon"),
          textile_weave_1 = require("textile-weave");
      var Manager = function () {
        _createClass(Manager, null, [{
          key: "getId",
          value: function getId(t, e) {
            return t + "->" + e;
          }
        }, {
          key: "calculateMeanBetween",
          value: function calculateMeanBetween(t, e) {
            var n = e.count + t.count;return (t.between * t.count + e.between * e.count) / n;
          }
        }, {
          key: "maxDate",
          value: function maxDate(t, e) {
            var n = luxon_1.DateTime.max(luxon_1.DateTime.fromISO(t), luxon_1.DateTime.fromISO(e));return n ? n.toISO() : t;
          }
        }]);

        function Manager(t) {
          _classCallCheck(this, Manager);

          this.transitions = t;
        }

        _createClass(Manager, [{
          key: "count",
          value: function count() {
            return this.transitions.map(function (t) {
              return t.count;
            }).reduce(function (t, e) {
              return t + e;
            }, 0);
          }
        }, {
          key: "getTransition",
          value: function getTransition(t, e) {
            var n = Manager.getId(t, e);return this.transitions.find(function (t) {
              return t.id === n;
            });
          }
        }, {
          key: "visitationCountFrom",
          value: function visitationCountFrom(t) {
            return this.queryFrom(t).map(function (t) {
              return t.count;
            }).reduce(function (t, e) {
              return t + e;
            }, 0);
          }
        }, {
          key: "visitationCountTo",
          value: function visitationCountTo(t) {
            return this.queryTo(t).map(function (t) {
              return t.count;
            }).reduce(function (t, e) {
              return t + e;
            }, 0);
          }
        }, {
          key: "queryFrom",
          value: function queryFrom(t) {
            return this.transitions.filter(function (e) {
              return e.from === t;
            });
          }
        }, {
          key: "queryTo",
          value: function queryTo(t) {
            return this.transitions.filter(function (e) {
              return e.to === t;
            });
          }
        }, {
          key: "rankOutboundPercentileForPlaceId",
          value: function rankOutboundPercentileForPlaceId(t, e) {
            var n = {};var _iteratorNormalCompletion17 = true;
            var _didIteratorError17 = false;
            var _iteratorError17 = undefined;

            try {
              for (var _iterator17 = this.transitions[Symbol.iterator](), _step17; !(_iteratorNormalCompletion17 = (_step17 = _iterator17.next()).done); _iteratorNormalCompletion17 = true) {
                var _t8 = _step17.value;
                n[_t8.from] = _t8.count + (n[_t8.from] || 0);
              }
            } catch (err) {
              _didIteratorError17 = true;
              _iteratorError17 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion17 && _iterator17.return) {
                  _iterator17.return();
                }
              } finally {
                if (_didIteratorError17) {
                  throw _iteratorError17;
                }
              }
            }

            if (!(t in n)) return;var s = 0,
                i = 0;for (var _e9 in n) {
              n.hasOwnProperty(_e9) && (i += 1, _e9 !== t && n[_e9] > n[t] && (s += 1));
            }return e ? s >= e ? 0 : (e - s) / e : (i - s) / i;
          }
        }, {
          key: "rankInboundPercentileForPlaceId",
          value: function rankInboundPercentileForPlaceId(t, e) {
            var n = {};var _iteratorNormalCompletion18 = true;
            var _didIteratorError18 = false;
            var _iteratorError18 = undefined;

            try {
              for (var _iterator18 = this.transitions[Symbol.iterator](), _step18; !(_iteratorNormalCompletion18 = (_step18 = _iterator18.next()).done); _iteratorNormalCompletion18 = true) {
                var _t9 = _step18.value;
                n[_t9.to] = _t9.count + (n[_t9.to] || 0);
              }
            } catch (err) {
              _didIteratorError18 = true;
              _iteratorError18 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion18 && _iterator18.return) {
                  _iterator18.return();
                }
              } finally {
                if (_didIteratorError18) {
                  throw _iteratorError18;
                }
              }
            }

            if (!(t in n)) return;var s = 0,
                i = 0;for (var _e10 in n) {
              n.hasOwnProperty(_e10) && (i += 1, _e10 !== t && n[_e10] > n[t] && (s += 1));
            }return e ? s >= e ? 0 : (e - s) / e : (i - s) / i;
          }
        }, {
          key: "add",
          value: function add(t, e, n, s, i) {
            var r = Manager.getId(t, e),
                o = { id: r, from: t, to: e, value: n, between: s, count: 1, parentId: this.id, created: i, lastObserved: i },
                a = this.transitions.findIndex(function (t) {
              return t.id === r;
            });a > -1 ? (this.transitions[a].between = Manager.calculateMeanBetween(this.transitions[a], o), this.transitions[a].count += 1, this.transitions[a].value = n, this.transitions[a].lastObserved = i) : this.transitions.push(o);
          }
        }, {
          key: "merge",
          value: function merge(t, e) {
            var _this22 = this;

            var n = [],
                s = [],
                i = this.transitions.filter(function (n) {
              return !(n.from !== t && n.to !== t || n.from !== e && n.to !== e);
            });i.forEach(function (t) {
              var e = _this22.transitions.findIndex(function (e) {
                return t.id === e.id;
              });e > -1 && (s.push(_this22.transitions[e].id), _this22.transitions.splice(e, 1));
            });var r = this.transitions.filter(function (t) {
              return t.from === e;
            });r.forEach(function (e) {
              var n = Manager.getId(t, e.to),
                  i = { id: n, from: t, to: e.to, value: 0, between: e.between, count: e.count, parentId: _this22.id, created: e.created, lastObserved: e.lastObserved },
                  r = _this22.transitions.findIndex(function (t) {
                return t.id === n;
              });r > -1 ? (_this22.transitions[r].between = Manager.calculateMeanBetween(_this22.transitions[r], i), _this22.transitions[r].count += i.count, _this22.transitions[r].created = Manager.maxDate(i.created, _this22.transitions[r].created), _this22.transitions[r].lastObserved = Manager.maxDate(i.lastObserved, _this22.transitions[r].lastObserved)) : _this22.transitions.push(i);var o = _this22.transitions.findIndex(function (t) {
                return e.id === t.id;
              });o > -1 && (s.push(_this22.transitions[o].id), _this22.transitions.splice(o, 1));
            });var o = this.transitions.filter(function (t) {
              return t.to === e;
            });o.forEach(function (e) {
              var s = Manager.getId(e.from, t),
                  i = { id: s, from: e.from, to: t, value: e.value, between: e.between, count: e.count, parentId: _this22.id, created: e.created, lastObserved: e.lastObserved },
                  r = _this22.transitions.findIndex(function (t) {
                return t.id === s;
              });r > -1 ? (_this22.transitions[r].between = Manager.calculateMeanBetween(_this22.transitions[r], i), _this22.transitions[r].count += i.count, _this22.transitions[r].created = Manager.maxDate(i.created, _this22.transitions[r].created), _this22.transitions[r].lastObserved = Manager.maxDate(i.lastObserved, _this22.transitions[r].lastObserved)) : _this22.transitions.push(i);var o = _this22.transitions.findIndex(function (t) {
                return e.id === t.id;
              });o > -1 && (n.push({ updated: _this22.transitions[o].id, removed: i.id }), _this22.transitions.splice(o, 1));
            });var _iteratorNormalCompletion19 = true;
            var _didIteratorError19 = false;
            var _iteratorError19 = undefined;

            try {
              for (var _iterator19 = n[Symbol.iterator](), _step19; !(_iteratorNormalCompletion19 = (_step19 = _iterator19.next()).done); _iteratorNormalCompletion19 = true) {
                var _t10 = _step19.value;
                pubsub.publishSync("transitions.merge", _t10);
              }
            } catch (err) {
              _didIteratorError19 = true;
              _iteratorError19 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion19 && _iterator19.return) {
                  _iterator19.return();
                }
              } finally {
                if (_didIteratorError19) {
                  throw _iteratorError19;
                }
              }
            }

            var _iteratorNormalCompletion20 = true;
            var _didIteratorError20 = false;
            var _iteratorError20 = undefined;

            try {
              for (var _iterator20 = s[Symbol.iterator](), _step20; !(_iteratorNormalCompletion20 = (_step20 = _iterator20.next()).done); _iteratorNormalCompletion20 = true) {
                var _t11 = _step20.value;
                pubsub.publishSync("transitions.remove", _t11);
              }
            } catch (err) {
              _didIteratorError20 = true;
              _iteratorError20 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion20 && _iterator20.return) {
                  _iterator20.return();
                }
              } finally {
                if (_didIteratorError20) {
                  throw _iteratorError20;
                }
              }
            }
          }
        }, {
          key: "remove",
          value: function remove(t) {
            var _this23 = this;

            var e = [],
                n = this.transitions.filter(function (e) {
              return e.from === t || e.to === t;
            });n.forEach(function (t) {
              var n = _this23.transitions.findIndex(function (e) {
                return t.id === e.id;
              });n > -1 && (e.push(_this23.transitions[n].id), _this23.transitions.splice(n, 1));
            });var _iteratorNormalCompletion21 = true;
            var _didIteratorError21 = false;
            var _iteratorError21 = undefined;

            try {
              for (var _iterator21 = e[Symbol.iterator](), _step21; !(_iteratorNormalCompletion21 = (_step21 = _iterator21.next()).done); _iteratorNormalCompletion21 = true) {
                var _t12 = _step21.value;
                pubsub.publishSync("transitions.remove", _t12);
              }
            } catch (err) {
              _didIteratorError21 = true;
              _iteratorError21 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion21 && _iterator21.return) {
                  _iterator21.return();
                }
              } finally {
                if (_didIteratorError21) {
                  throw _iteratorError21;
                }
              }
            }
          }
        }, {
          key: "getLatest",
          value: function getLatest() {
            var t = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 1;
            return this.transitions.slice(0).map(function (t) {
              return t.created = luxon_1.DateTime.fromISO(t.created).valueOf(), t;
            }).sort(function (t, e) {
              return e.created - t.created;
            }).slice(0, t);
          }
        }, {
          key: "toGraph",
          value: function toGraph() {
            var t = new textile_weave_1.DiGraph(new Map([["id", this.id]]));
            var _loop3 = function _loop3(e) {
              var n = new Map(Object.getOwnPropertyNames(e).map(function (t) {
                return [t, e[t]];
              }));t.addEdge(e.from, e.to, n);
            };

            var _iteratorNormalCompletion22 = true;
            var _didIteratorError22 = false;
            var _iteratorError22 = undefined;

            try {
              for (var _iterator22 = this.transitions[Symbol.iterator](), _step22; !(_iteratorNormalCompletion22 = (_step22 = _iterator22.next()).done); _iteratorNormalCompletion22 = true) {
                var e = _step22.value;

                _loop3(e);
              }
            } catch (err) {
              _didIteratorError22 = true;
              _iteratorError22 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion22 && _iterator22.return) {
                  _iterator22.return();
                }
              } finally {
                if (_didIteratorError22) {
                  throw _iteratorError22;
                }
              }
            }

            return t;
          }
        }, {
          key: "centralityMetrics",
          value: function centralityMetrics() {
            var t = this.toGraph(),
                e = textile_weave_1.Algorithms.degreeCentrality(t),
                n = textile_weave_1.Algorithms.eigenvectorCentrality(t, "count", 500),
                s = new Map();var _iteratorNormalCompletion23 = true;
            var _didIteratorError23 = false;
            var _iteratorError23 = undefined;

            try {
              for (var _iterator23 = t[Symbol.iterator](), _step23; !(_iteratorNormalCompletion23 = (_step23 = _iterator23.next()).done); _iteratorNormalCompletion23 = true) {
                var i = _step23.value;
                s.set(i, { degree: e.get(i), eigenvector: n.get(i) });
              }
            } catch (err) {
              _didIteratorError23 = true;
              _iteratorError23 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion23 && _iterator23.return) {
                  _iterator23.return();
                }
              } finally {
                if (_didIteratorError23) {
                  throw _iteratorError23;
                }
              }
            }

            return s;
          }
        }]);

        return Manager;
      }();

      exports.Manager = Manager;
    }, { "luxon": 22, "pubsub-js": 24, "textile-weave": 63 }], 63: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Graph_1 = require("./src/Graph");exports.Graph = Graph_1.Graph;var DiGraph_1 = require("./src/DiGraph");exports.DiGraph = DiGraph_1.DiGraph;var Algorithms = require("./src/Algorithms");exports.Algorithms = Algorithms;
    }, { "./src/Algorithms": 64, "./src/DiGraph": 65, "./src/Graph": 66 }], 64: [function (require, module, exports) {
      "use strict";

      var _marked = /*#__PURE__*/regeneratorRuntime.mark(permutations),
          _marked2 = /*#__PURE__*/regeneratorRuntime.mark(combinations);

      Object.defineProperty(exports, "__esModule", { value: !0 });var index_1 = require("../index");function degreeCentrality(e) {
        var t = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : "both";
        var o = 1 / (e.nodeCount() - 1),
            n = new Map();var r = void 0;switch (t) {case "in":
            if (e instanceof index_1.DiGraph) {
              r = e.inDegreeIter();break;
            }case "out":
            if (e instanceof index_1.DiGraph) {
              r = e.outDegreeIter();break;
            }default:
            r = e.degreeIter();}var _iteratorNormalCompletion24 = true;
        var _didIteratorError24 = false;
        var _iteratorError24 = undefined;

        try {
          for (var _iterator24 = r[Symbol.iterator](), _step24; !(_iteratorNormalCompletion24 = (_step24 = _iterator24.next()).done); _iteratorNormalCompletion24 = true) {
            var _ref = _step24.value;

            var _ref2 = _slicedToArray(_ref, 2);

            var _e11 = _ref2[0];
            var _t13 = _ref2[1];
            n.set(_e11, (_t13 || 0) * o);
          }
        } catch (err) {
          _didIteratorError24 = true;
          _iteratorError24 = err;
        } finally {
          try {
            if (!_iteratorNormalCompletion24 && _iterator24.return) {
              _iterator24.return();
            }
          } finally {
            if (_didIteratorError24) {
              throw _iteratorError24;
            }
          }
        }

        return n;
      }exports.degreeCentrality = degreeCentrality;function eigenvectorCentrality(e, t) {
        var o = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : 100;
        var n = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : 1e-6;
        var r = new Map();if (0 === e.length) return r;var s = 1 / e.length;var _iteratorNormalCompletion25 = true;
        var _didIteratorError25 = false;
        var _iteratorError25 = undefined;

        try {
          for (var _iterator25 = e[Symbol.iterator](), _step25; !(_iteratorNormalCompletion25 = (_step25 = _iterator25.next()).done); _iteratorNormalCompletion25 = true) {
            var _t14 = _step25.value;
            r.set(_t14, s);
          }
        } catch (err) {
          _didIteratorError25 = true;
          _iteratorError25 = err;
        } finally {
          try {
            if (!_iteratorNormalCompletion25 && _iterator25.return) {
              _iterator25.return();
            }
          } finally {
            if (_didIteratorError25) {
              throw _iteratorError25;
            }
          }
        }

        var i = e.length * n;for (var _n4 = 0; _n4 < o; _n4++) {
          var _o = r;r = new Map(_o);var _iteratorNormalCompletion26 = true;
          var _didIteratorError26 = false;
          var _iteratorError26 = undefined;

          try {
            for (var _iterator26 = r.keys()[Symbol.iterator](), _step26; !(_iteratorNormalCompletion26 = (_step26 = _iterator26.next()).done); _iteratorNormalCompletion26 = true) {
              var _n6 = _step26.value;
              var _s6 = e.getNode(_n6);if (void 0 !== _s6) {
                var _iteratorNormalCompletion28 = true;
                var _didIteratorError28 = false;
                var _iteratorError28 = undefined;

                try {
                  for (var _iterator28 = _s6[Symbol.iterator](), _step28; !(_iteratorNormalCompletion28 = (_step28 = _iterator28.next()).done); _iteratorNormalCompletion28 = true) {
                    var _ref5 = _step28.value;

                    var _ref6 = _slicedToArray(_ref5, 2);

                    var _e13 = _ref6[0];
                    var _i6 = _ref6[1];
                    var _s7 = (_i6 || new Map()).get(t) || 1,
                        c = r.get(_e13),
                        a = _o.get(_n6);void 0 !== c && void 0 !== a && r.set(_e13, c + a * _s7);
                  }
                } catch (err) {
                  _didIteratorError28 = true;
                  _iteratorError28 = err;
                } finally {
                  try {
                    if (!_iteratorNormalCompletion28 && _iterator28.return) {
                      _iterator28.return();
                    }
                  } finally {
                    if (_didIteratorError28) {
                      throw _iteratorError28;
                    }
                  }
                }
              }
            }
          } catch (err) {
            _didIteratorError26 = true;
            _iteratorError26 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion26 && _iterator26.return) {
                _iterator26.return();
              }
            } finally {
              if (_didIteratorError26) {
                throw _iteratorError26;
              }
            }
          }

          var _n5 = Math.sqrt(Array.from(r.values()).reduce(function (e, t) {
            return Math.pow(t, 2) + e;
          }, 0));var _s5 = 0;var _iteratorNormalCompletion27 = true;
          var _didIteratorError27 = false;
          var _iteratorError27 = undefined;

          try {
            for (var _iterator27 = r[Symbol.iterator](), _step27; !(_iteratorNormalCompletion27 = (_step27 = _iterator27.next()).done); _iteratorNormalCompletion27 = true) {
              var _ref3 = _step27.value;

              var _ref4 = _slicedToArray(_ref3, 2);

              var _e12 = _ref4[0];
              var _t15 = _ref4[1];
              var _i5 = _t15 / _n5;r.set(_e12, _i5), _s5 += Math.abs(_i5 - (_o.get(_e12) || _i5));
            }
          } catch (err) {
            _didIteratorError27 = true;
            _iteratorError27 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion27 && _iterator27.return) {
                _iterator27.return();
              }
            } finally {
              if (_didIteratorError27) {
                throw _iteratorError27;
              }
            }
          }

          if (_s5 < i) return r;
        }return new Map();
      }exports.eigenvectorCentrality = eigenvectorCentrality;var swap = function swap(e, t, o) {
        var n = e[t];e[t] = e[o], e[o] = n;
      };function permutations(e, t) {
        var _iteratorNormalCompletion29, _didIteratorError29, _iteratorError29, _iterator29, _step29, _t16, o;

        return regeneratorRuntime.wrap(function permutations$(_context) {
          while (1) {
            switch (_context.prev = _context.next) {
              case 0:
                if (!(1 === (t = t || e.length))) {
                  _context.next = 29;
                  break;
                }

                _iteratorNormalCompletion29 = true;
                _didIteratorError29 = false;
                _iteratorError29 = undefined;
                _context.prev = 4;
                _iterator29 = e[Symbol.iterator]();

              case 6:
                if (_iteratorNormalCompletion29 = (_step29 = _iterator29.next()).done) {
                  _context.next = 13;
                  break;
                }

                _t16 = _step29.value;
                _context.next = 10;
                return [_t16];

              case 10:
                _iteratorNormalCompletion29 = true;
                _context.next = 6;
                break;

              case 13:
                _context.next = 19;
                break;

              case 15:
                _context.prev = 15;
                _context.t0 = _context["catch"](4);
                _didIteratorError29 = true;
                _iteratorError29 = _context.t0;

              case 19:
                _context.prev = 19;
                _context.prev = 20;

                if (!_iteratorNormalCompletion29 && _iterator29.return) {
                  _iterator29.return();
                }

              case 22:
                _context.prev = 22;

                if (!_didIteratorError29) {
                  _context.next = 25;
                  break;
                }

                throw _iteratorError29;

              case 25:
                return _context.finish(22);

              case 26:
                return _context.finish(19);

              case 27:
                _context.next = 30;
                break;

              case 29:
                for (o = 1; o <= t; o += 1) {
                  permutations(e, t - 1);swap(e, (t % 2 ? 1 : o) - 1, t - 1);
                }
              case 30:
              case "end":
                return _context.stop();
            }
          }
        }, _marked, this, [[4, 15, 19, 27], [20,, 22, 26]]);
      }function combinations(e, t) {
        var o, _iteratorNormalCompletion30, _didIteratorError30, _iteratorError30, _iterator30, _step30, _t17, _t18, n, r, _iteratorNormalCompletion31, _didIteratorError31, _iteratorError31, _iterator31, _step31, _e14;

        return regeneratorRuntime.wrap(function combinations$(_context2) {
          while (1) {
            switch (_context2.prev = _context2.next) {
              case 0:
                o = t || e.length;

                if (!(o === e.length)) {
                  _context2.next = 6;
                  break;
                }

                _context2.next = 4;
                return e;

              case 4:
                _context2.next = 67;
                break;

              case 6:
                if (!(1 === o)) {
                  _context2.next = 35;
                  break;
                }

                _iteratorNormalCompletion30 = true;
                _didIteratorError30 = false;
                _iteratorError30 = undefined;
                _context2.prev = 10;
                _iterator30 = e[Symbol.iterator]();

              case 12:
                if (_iteratorNormalCompletion30 = (_step30 = _iterator30.next()).done) {
                  _context2.next = 19;
                  break;
                }

                _t17 = _step30.value;
                _context2.next = 16;
                return [_t17];

              case 16:
                _iteratorNormalCompletion30 = true;
                _context2.next = 12;
                break;

              case 19:
                _context2.next = 25;
                break;

              case 21:
                _context2.prev = 21;
                _context2.t0 = _context2["catch"](10);
                _didIteratorError30 = true;
                _iteratorError30 = _context2.t0;

              case 25:
                _context2.prev = 25;
                _context2.prev = 26;

                if (!_iteratorNormalCompletion30 && _iterator30.return) {
                  _iterator30.return();
                }

              case 28:
                _context2.prev = 28;

                if (!_didIteratorError30) {
                  _context2.next = 31;
                  break;
                }

                throw _iteratorError30;

              case 31:
                return _context2.finish(28);

              case 32:
                return _context2.finish(25);

              case 33:
                _context2.next = 67;
                break;

              case 35:
                _t18 = 0;

              case 36:
                if (!(_t18 < e.length - o + 1)) {
                  _context2.next = 67;
                  break;
                }

                n = e.slice(_t18, _t18 + 1), r = combinations(e.slice(_t18 + 1), o - 1);
                _iteratorNormalCompletion31 = true;
                _didIteratorError31 = false;
                _iteratorError31 = undefined;
                _context2.prev = 41;
                _iterator31 = r[Symbol.iterator]();

              case 43:
                if (_iteratorNormalCompletion31 = (_step31 = _iterator31.next()).done) {
                  _context2.next = 50;
                  break;
                }

                _e14 = _step31.value;
                _context2.next = 47;
                return n.concat(_e14);

              case 47:
                _iteratorNormalCompletion31 = true;
                _context2.next = 43;
                break;

              case 50:
                _context2.next = 56;
                break;

              case 52:
                _context2.prev = 52;
                _context2.t1 = _context2["catch"](41);
                _didIteratorError31 = true;
                _iteratorError31 = _context2.t1;

              case 56:
                _context2.prev = 56;
                _context2.prev = 57;

                if (!_iteratorNormalCompletion31 && _iterator31.return) {
                  _iterator31.return();
                }

              case 59:
                _context2.prev = 59;

                if (!_didIteratorError31) {
                  _context2.next = 62;
                  break;
                }

                throw _iteratorError31;

              case 62:
                return _context2.finish(59);

              case 63:
                return _context2.finish(56);

              case 64:
                _t18++;
                _context2.next = 36;
                break;

              case 67:
              case "end":
                return _context2.stop();
            }
          }
        }, _marked2, this, [[10, 21, 25, 33], [26,, 28, 32], [41, 52, 56, 64], [57,, 59, 63]]);
      }function completeGraph(e, t) {
        var o = void 0 !== t ? t : new index_1.Graph();if (o.clear(), e > 1) {
          var _t19 = o.isDirected ? Array.from(permutations([].concat(_toConsumableArray(Array(e).keys())), 2)) : Array.from(combinations([].concat(_toConsumableArray(Array(e).keys())), 2));var _iteratorNormalCompletion32 = true;
          var _didIteratorError32 = false;
          var _iteratorError32 = undefined;

          try {
            for (var _iterator32 = _t19[Symbol.iterator](), _step32; !(_iteratorNormalCompletion32 = (_step32 = _iterator32.next()).done); _iteratorNormalCompletion32 = true) {
              var _ref7 = _step32.value;

              var _ref8 = _slicedToArray(_ref7, 2);

              var _e15 = _ref8[0];
              var n = _ref8[1];
              o.addEdge(_e15, n);
            }
          } catch (err) {
            _didIteratorError32 = true;
            _iteratorError32 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion32 && _iterator32.return) {
                _iterator32.return();
              }
            } finally {
              if (_didIteratorError32) {
                throw _iteratorError32;
              }
            }
          }
        }return o;
      }exports.completeGraph = completeGraph;
    }, { "../index": 63 }], 65: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Graph_1 = require("./Graph");
      var DiGraph = function (_Graph_1$Graph) {
        _inherits(DiGraph, _Graph_1$Graph);

        function DiGraph(e) {
          var _this24;

          _classCallCheck(this, DiGraph);

          (_this24 = _possibleConstructorReturn(this, (DiGraph.__proto__ || Object.getPrototypeOf(DiGraph)).call(this, e)), _this24), _this24.isDirected = !0, _this24.succ = _this24.edge, _this24.pred = new Map();return _this24;
        }

        _createClass(DiGraph, [{
          key: "addNode",
          value: function addNode(e, t) {
            this.edge.has(e) ? void 0 !== t && this.node.set(e, new Map([].concat(_toConsumableArray(this.node.get(e) || new Map()), _toConsumableArray(t)))) : (this.edge.set(e, new Map()), this.pred.set(e, new Map()), this.node.set(e, t));
          }
        }, {
          key: "removeNode",
          value: function removeNode(e) {
            var _this25 = this;

            if (this.node.delete(e)) {
              var t = this.edge.get(e);void 0 !== t && (t.forEach(function (t, s) {
                var i = _this25.pred.get(s);void 0 !== i && i.delete(e);
              }, this), this.edge.delete(e)), void 0 !== (t = this.pred.get(e)) && (t.forEach(function (t, s) {
                var i = _this25.edge.get(s);void 0 !== i && i.delete(e);
              }, this), this.pred.delete(e));
            }
          }
        }, {
          key: "addEdge",
          value: function addEdge(e, t, s) {
            this.edge.has(e) || (this.edge.set(e, new Map()), this.pred.set(e, new Map()), this.node.set(e, new Map())), this.edge.has(t) || (this.edge.set(t, new Map()), this.pred.set(t, new Map()), this.node.set(t, new Map()));var i = this.edge.get(e);if (void 0 !== i) {
              var o = i.get(t) || new Map();void 0 !== s && (o = new Map([].concat(_toConsumableArray(o), _toConsumableArray(s)))), i.set(t, o);var d = this.pred.get(t);void 0 !== d && d.set(e, o);
            }
          }
        }, {
          key: "removeEdge",
          value: function removeEdge(e, t) {
            var s = this.edge.get(e);if (void 0 !== s && s.delete(t)) {
              var _s8 = this.pred.get(t);void 0 !== _s8 && _s8.delete(e);
            }
          }
        }, {
          key: "hasSuccessor",
          value: function hasSuccessor(e, t) {
            var s = this.edge.get(e);return this.edge.has(e) && void 0 !== s && s.has(t);
          }
        }, {
          key: "hasPredecessor",
          value: function hasPredecessor(e, t) {
            var s = this.pred.get(e);return this.pred.has(e) && void 0 !== s && s.has(t);
          }
        }, {
          key: "successors",
          value: function successors(e) {
            var t = this.edge.get(e);if (void 0 !== t) return t.keys();
          }
        }, {
          key: "predecessors",
          value: function predecessors(e) {
            var t = this.pred.get(e);if (void 0 !== t) return t.keys();
          }
        }, {
          key: "neighbors",
          value: function neighbors(e) {
            return this.successors(e);
          }
        }, {
          key: "edges",
          value: /*#__PURE__*/regeneratorRuntime.mark(function edges() {
            for (var _len3 = arguments.length, e = Array(_len3), _key3 = 0; _key3 < _len3; _key3++) {
              e[_key3] = arguments[_key3];
            }

            var _iteratorNormalCompletion33, _didIteratorError33, _iteratorError33, _iterator33, _step33, t, _e16, _iteratorNormalCompletion34, _didIteratorError34, _iteratorError34, _iterator34, _step34, _ref9, _ref10, s, i;

            return regeneratorRuntime.wrap(function edges$(_context3) {
              while (1) {
                switch (_context3.prev = _context3.next) {
                  case 0:
                    _iteratorNormalCompletion33 = true;
                    _didIteratorError33 = false;
                    _iteratorError33 = undefined;
                    _context3.prev = 3;
                    _iterator33 = (e.length > 0 ? e : this.edge.keys())[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion33 = (_step33 = _iterator33.next()).done) {
                      _context3.next = 41;
                      break;
                    }

                    t = _step33.value;
                    _e16 = this.edge.get(t);

                    if (!(void 0 !== _e16)) {
                      _context3.next = 38;
                      break;
                    }

                    _iteratorNormalCompletion34 = true;
                    _didIteratorError34 = false;
                    _iteratorError34 = undefined;
                    _context3.prev = 12;
                    _iterator34 = _e16[Symbol.iterator]();

                  case 14:
                    if (_iteratorNormalCompletion34 = (_step34 = _iterator34.next()).done) {
                      _context3.next = 24;
                      break;
                    }

                    _ref9 = _step34.value;
                    _ref10 = _slicedToArray(_ref9, 2);
                    s = _ref10[0];
                    i = _ref10[1];
                    _context3.next = 21;
                    return [t, s, i];

                  case 21:
                    _iteratorNormalCompletion34 = true;
                    _context3.next = 14;
                    break;

                  case 24:
                    _context3.next = 30;
                    break;

                  case 26:
                    _context3.prev = 26;
                    _context3.t0 = _context3["catch"](12);
                    _didIteratorError34 = true;
                    _iteratorError34 = _context3.t0;

                  case 30:
                    _context3.prev = 30;
                    _context3.prev = 31;

                    if (!_iteratorNormalCompletion34 && _iterator34.return) {
                      _iterator34.return();
                    }

                  case 33:
                    _context3.prev = 33;

                    if (!_didIteratorError34) {
                      _context3.next = 36;
                      break;
                    }

                    throw _iteratorError34;

                  case 36:
                    return _context3.finish(33);

                  case 37:
                    return _context3.finish(30);

                  case 38:
                    _iteratorNormalCompletion33 = true;
                    _context3.next = 5;
                    break;

                  case 41:
                    _context3.next = 47;
                    break;

                  case 43:
                    _context3.prev = 43;
                    _context3.t1 = _context3["catch"](3);
                    _didIteratorError33 = true;
                    _iteratorError33 = _context3.t1;

                  case 47:
                    _context3.prev = 47;
                    _context3.prev = 48;

                    if (!_iteratorNormalCompletion33 && _iterator33.return) {
                      _iterator33.return();
                    }

                  case 50:
                    _context3.prev = 50;

                    if (!_didIteratorError33) {
                      _context3.next = 53;
                      break;
                    }

                    throw _iteratorError33;

                  case 53:
                    return _context3.finish(50);

                  case 54:
                    return _context3.finish(47);

                  case 55:
                  case "end":
                    return _context3.stop();
                }
              }
            }, edges, this, [[3, 43, 47, 55], [12, 26, 30, 38], [31,, 33, 37], [48,, 50, 54]]);
          })
        }, {
          key: "outEdges",
          value: /*#__PURE__*/regeneratorRuntime.mark(function outEdges() {
            var _args4 = arguments;
            return regeneratorRuntime.wrap(function outEdges$(_context4) {
              while (1) {
                switch (_context4.prev = _context4.next) {
                  case 0:
                    return _context4.delegateYield(this.edges.apply(this, _args4), "t0", 1);

                  case 1:
                  case "end":
                    return _context4.stop();
                }
              }
            }, outEdges, this);
          })
        }, {
          key: "inEdges",
          value: /*#__PURE__*/regeneratorRuntime.mark(function inEdges() {
            for (var _len4 = arguments.length, e = Array(_len4), _key4 = 0; _key4 < _len4; _key4++) {
              e[_key4] = arguments[_key4];
            }

            var _iteratorNormalCompletion35, _didIteratorError35, _iteratorError35, _iterator35, _step35, t, _e17, _iteratorNormalCompletion36, _didIteratorError36, _iteratorError36, _iterator36, _step36, _ref11, _ref12, s, i;

            return regeneratorRuntime.wrap(function inEdges$(_context5) {
              while (1) {
                switch (_context5.prev = _context5.next) {
                  case 0:
                    _iteratorNormalCompletion35 = true;
                    _didIteratorError35 = false;
                    _iteratorError35 = undefined;
                    _context5.prev = 3;
                    _iterator35 = (e.length > 0 ? e : this.pred.keys())[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion35 = (_step35 = _iterator35.next()).done) {
                      _context5.next = 41;
                      break;
                    }

                    t = _step35.value;
                    _e17 = this.pred.get(t);

                    if (!(void 0 !== _e17)) {
                      _context5.next = 38;
                      break;
                    }

                    _iteratorNormalCompletion36 = true;
                    _didIteratorError36 = false;
                    _iteratorError36 = undefined;
                    _context5.prev = 12;
                    _iterator36 = _e17[Symbol.iterator]();

                  case 14:
                    if (_iteratorNormalCompletion36 = (_step36 = _iterator36.next()).done) {
                      _context5.next = 24;
                      break;
                    }

                    _ref11 = _step36.value;
                    _ref12 = _slicedToArray(_ref11, 2);
                    s = _ref12[0];
                    i = _ref12[1];
                    _context5.next = 21;
                    return [t, s, i];

                  case 21:
                    _iteratorNormalCompletion36 = true;
                    _context5.next = 14;
                    break;

                  case 24:
                    _context5.next = 30;
                    break;

                  case 26:
                    _context5.prev = 26;
                    _context5.t0 = _context5["catch"](12);
                    _didIteratorError36 = true;
                    _iteratorError36 = _context5.t0;

                  case 30:
                    _context5.prev = 30;
                    _context5.prev = 31;

                    if (!_iteratorNormalCompletion36 && _iterator36.return) {
                      _iterator36.return();
                    }

                  case 33:
                    _context5.prev = 33;

                    if (!_didIteratorError36) {
                      _context5.next = 36;
                      break;
                    }

                    throw _iteratorError36;

                  case 36:
                    return _context5.finish(33);

                  case 37:
                    return _context5.finish(30);

                  case 38:
                    _iteratorNormalCompletion35 = true;
                    _context5.next = 5;
                    break;

                  case 41:
                    _context5.next = 47;
                    break;

                  case 43:
                    _context5.prev = 43;
                    _context5.t1 = _context5["catch"](3);
                    _didIteratorError35 = true;
                    _iteratorError35 = _context5.t1;

                  case 47:
                    _context5.prev = 47;
                    _context5.prev = 48;

                    if (!_iteratorNormalCompletion35 && _iterator35.return) {
                      _iterator35.return();
                    }

                  case 50:
                    _context5.prev = 50;

                    if (!_didIteratorError35) {
                      _context5.next = 53;
                      break;
                    }

                    throw _iteratorError35;

                  case 53:
                    return _context5.finish(50);

                  case 54:
                    return _context5.finish(47);

                  case 55:
                  case "end":
                    return _context5.stop();
                }
              }
            }, inEdges, this, [[3, 43, 47, 55], [12, 26, 30, 38], [31,, 33, 37], [48,, 50, 54]]);
          })
        }, {
          key: "degree",
          value: function degree(e, t) {
            var s = this.outDegree(e, t),
                i = this.inDegree(e, t);if (void 0 !== s && void 0 !== i) return s + i;
          }
        }, {
          key: "degreeIter",
          value: /*#__PURE__*/regeneratorRuntime.mark(function degreeIter(e) {
            var _iteratorNormalCompletion37, _didIteratorError37, _iteratorError37, _iterator37, _step37, t, s, i, o;

            return regeneratorRuntime.wrap(function degreeIter$(_context6) {
              while (1) {
                switch (_context6.prev = _context6.next) {
                  case 0:
                    _iteratorNormalCompletion37 = true;
                    _didIteratorError37 = false;
                    _iteratorError37 = undefined;
                    _context6.prev = 3;
                    _iterator37 = this.succ.keys()[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion37 = (_step37 = _iterator37.next()).done) {
                      _context6.next = 15;
                      break;
                    }

                    t = _step37.value;
                    s = this.outDegree(t, e), i = this.inDegree(t, e);
                    o = void 0;
                    void 0 !== s && void 0 !== i && (o = s + i);
                    _context6.next = 12;
                    return [t, o];

                  case 12:
                    _iteratorNormalCompletion37 = true;
                    _context6.next = 5;
                    break;

                  case 15:
                    _context6.next = 21;
                    break;

                  case 17:
                    _context6.prev = 17;
                    _context6.t0 = _context6["catch"](3);
                    _didIteratorError37 = true;
                    _iteratorError37 = _context6.t0;

                  case 21:
                    _context6.prev = 21;
                    _context6.prev = 22;

                    if (!_iteratorNormalCompletion37 && _iterator37.return) {
                      _iterator37.return();
                    }

                  case 24:
                    _context6.prev = 24;

                    if (!_didIteratorError37) {
                      _context6.next = 27;
                      break;
                    }

                    throw _iteratorError37;

                  case 27:
                    return _context6.finish(24);

                  case 28:
                    return _context6.finish(21);

                  case 29:
                  case "end":
                    return _context6.stop();
                }
              }
            }, degreeIter, this, [[3, 17, 21, 29], [22,, 24, 28]]);
          })
        }, {
          key: "inDegree",
          value: function inDegree(e, t) {
            var s = this.pred.get(e);if (void 0 !== s) {
              if (void 0 === t) return s.size;{
                var _e18 = 0;return s.forEach(function (s) {
                  var i = void 0 !== s ? s.get(t) : void 0;_e18 += +(void 0 !== i ? i : 1);
                }), _e18;
              }
            }
          }
        }, {
          key: "outDegree",
          value: function outDegree(e, t) {
            var s = this.succ.get(e);if (void 0 !== s) {
              if (void 0 === t) return s.size;{
                var _e19 = 0;return s.forEach(function (s) {
                  var i = void 0 !== s ? s.get(t) : void 0;_e19 += +(void 0 !== i ? i : 1);
                }), _e19;
              }
            }
          }
        }, {
          key: "inDegreeIter",
          value: /*#__PURE__*/regeneratorRuntime.mark(function inDegreeIter(e) {
            var _iteratorNormalCompletion38, _didIteratorError38, _iteratorError38, _iterator38, _step38, _ref13, _ref14, t;

            return regeneratorRuntime.wrap(function inDegreeIter$(_context7) {
              while (1) {
                switch (_context7.prev = _context7.next) {
                  case 0:
                    _iteratorNormalCompletion38 = true;
                    _didIteratorError38 = false;
                    _iteratorError38 = undefined;
                    _context7.prev = 3;
                    _iterator38 = this.nodes()[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion38 = (_step38 = _iterator38.next()).done) {
                      _context7.next = 14;
                      break;
                    }

                    _ref13 = _step38.value;
                    _ref14 = _slicedToArray(_ref13, 1);
                    t = _ref14[0];
                    _context7.next = 11;
                    return [t, this.inDegree(t, e)];

                  case 11:
                    _iteratorNormalCompletion38 = true;
                    _context7.next = 5;
                    break;

                  case 14:
                    _context7.next = 20;
                    break;

                  case 16:
                    _context7.prev = 16;
                    _context7.t0 = _context7["catch"](3);
                    _didIteratorError38 = true;
                    _iteratorError38 = _context7.t0;

                  case 20:
                    _context7.prev = 20;
                    _context7.prev = 21;

                    if (!_iteratorNormalCompletion38 && _iterator38.return) {
                      _iterator38.return();
                    }

                  case 23:
                    _context7.prev = 23;

                    if (!_didIteratorError38) {
                      _context7.next = 26;
                      break;
                    }

                    throw _iteratorError38;

                  case 26:
                    return _context7.finish(23);

                  case 27:
                    return _context7.finish(20);

                  case 28:
                  case "end":
                    return _context7.stop();
                }
              }
            }, inDegreeIter, this, [[3, 16, 20, 28], [21,, 23, 27]]);
          })
        }, {
          key: "outDegreeIter",
          value: /*#__PURE__*/regeneratorRuntime.mark(function outDegreeIter(e) {
            var _iteratorNormalCompletion39, _didIteratorError39, _iteratorError39, _iterator39, _step39, _ref15, _ref16, t;

            return regeneratorRuntime.wrap(function outDegreeIter$(_context8) {
              while (1) {
                switch (_context8.prev = _context8.next) {
                  case 0:
                    _iteratorNormalCompletion39 = true;
                    _didIteratorError39 = false;
                    _iteratorError39 = undefined;
                    _context8.prev = 3;
                    _iterator39 = this.nodes()[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion39 = (_step39 = _iterator39.next()).done) {
                      _context8.next = 14;
                      break;
                    }

                    _ref15 = _step39.value;
                    _ref16 = _slicedToArray(_ref15, 1);
                    t = _ref16[0];
                    _context8.next = 11;
                    return [t, this.outDegree(t, e)];

                  case 11:
                    _iteratorNormalCompletion39 = true;
                    _context8.next = 5;
                    break;

                  case 14:
                    _context8.next = 20;
                    break;

                  case 16:
                    _context8.prev = 16;
                    _context8.t0 = _context8["catch"](3);
                    _didIteratorError39 = true;
                    _iteratorError39 = _context8.t0;

                  case 20:
                    _context8.prev = 20;
                    _context8.prev = 21;

                    if (!_iteratorNormalCompletion39 && _iterator39.return) {
                      _iterator39.return();
                    }

                  case 23:
                    _context8.prev = 23;

                    if (!_didIteratorError39) {
                      _context8.next = 26;
                      break;
                    }

                    throw _iteratorError39;

                  case 26:
                    return _context8.finish(23);

                  case 27:
                    return _context8.finish(20);

                  case 28:
                  case "end":
                    return _context8.stop();
                }
              }
            }, outDegreeIter, this, [[3, 16, 20, 28], [21,, 23, 27]]);
          })
        }, {
          key: "clear",
          value: function clear() {
            _get(DiGraph.prototype.__proto__ || Object.getPrototypeOf(DiGraph.prototype), "clear", this).call(this), this.pred.clear();
          }
        }, {
          key: "reversed",
          value: function reversed() {
            var e = new DiGraph();var _iteratorNormalCompletion40 = true;
            var _didIteratorError40 = false;
            var _iteratorError40 = undefined;

            try {
              for (var _iterator40 = this.nodes()[Symbol.iterator](), _step40; !(_iteratorNormalCompletion40 = (_step40 = _iterator40.next()).done); _iteratorNormalCompletion40 = true) {
                var _ref17 = _step40.value;

                var _ref18 = _slicedToArray(_ref17, 2);

                var t = _ref18[0];
                var s = _ref18[1];
                e.addNode(t, s);
              }
            } catch (err) {
              _didIteratorError40 = true;
              _iteratorError40 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion40 && _iterator40.return) {
                  _iterator40.return();
                }
              } finally {
                if (_didIteratorError40) {
                  throw _iteratorError40;
                }
              }
            }

            var _iteratorNormalCompletion41 = true;
            var _didIteratorError41 = false;
            var _iteratorError41 = undefined;

            try {
              for (var _iterator41 = this.edges()[Symbol.iterator](), _step41; !(_iteratorNormalCompletion41 = (_step41 = _iterator41.next()).done); _iteratorNormalCompletion41 = true) {
                var _ref19 = _step41.value;

                var _ref20 = _slicedToArray(_ref19, 3);

                var _t20 = _ref20[0];
                var _s9 = _ref20[1];
                var i = _ref20[2];
                e.addEdge(_s9, _t20, void 0 !== i ? new Map(i) : void 0);
              }
            } catch (err) {
              _didIteratorError41 = true;
              _iteratorError41 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion41 && _iterator41.return) {
                  _iterator41.return();
                }
              } finally {
                if (_didIteratorError41) {
                  throw _iteratorError41;
                }
              }
            }

            return e.graph = void 0 !== this.graph ? new Map(this.graph) : void 0, e.node = new Map(this.node), e;
          }
        }], [{
          key: "fromEdges",
          value: function fromEdges(e, t) {
            var s = new DiGraph(t);var _iteratorNormalCompletion42 = true;
            var _didIteratorError42 = false;
            var _iteratorError42 = undefined;

            try {
              for (var _iterator42 = e[Symbol.iterator](), _step42; !(_iteratorNormalCompletion42 = (_step42 = _iterator42.next()).done); _iteratorNormalCompletion42 = true) {
                var _ref21 = _step42.value;

                var _ref22 = _slicedToArray(_ref21, 3);

                var _t21 = _ref22[0];
                var i = _ref22[1];
                var o = _ref22[2];
                s.addEdge(_t21, i, o);
              }
            } catch (err) {
              _didIteratorError42 = true;
              _iteratorError42 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion42 && _iterator42.return) {
                  _iterator42.return();
                }
              } finally {
                if (_didIteratorError42) {
                  throw _iteratorError42;
                }
              }
            }

            return s;
          }
        }, {
          key: "fromNeighbors",
          value: function fromNeighbors(e, t) {
            var s = new DiGraph(t);return e.forEach(function (e, t) {
              e.forEach(function (e) {
                return s.addEdge(t, e);
              });
            }), s;
          }
        }]);

        return DiGraph;
      }(Graph_1.Graph);

      exports.DiGraph = DiGraph;
    }, { "./Graph": 66 }], 66: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var ts_deepcopy_1 = require("ts-deepcopy");
      var Graph = function () {
        function Graph(e) {
          _classCallCheck(this, Graph);

          this.isDirected = !1, this.graph = e, this.node = new Map(), this.edge = new Map();
        }

        _createClass(Graph, [{
          key: "getNode",
          value: function getNode(e) {
            return this.edge.get(e);
          }
        }, {
          key: "addNode",
          value: function addNode(e, t) {
            this.node.has(e) ? void 0 !== t && this.node.set(e, new Map([].concat(_toConsumableArray(this.node.get(e) || new Map()), _toConsumableArray(t)))) : (this.edge.set(e, new Map()), this.node.set(e, t));
          }
        }, {
          key: "removeNode",
          value: function removeNode(e) {
            if (this.node.delete(e)) {
              var t = this.edge.get(e);if (void 0 !== t) {
                var _iteratorNormalCompletion43 = true;
                var _didIteratorError43 = false;
                var _iteratorError43 = undefined;

                try {
                  for (var _iterator43 = t.keys()[Symbol.iterator](), _step43; !(_iteratorNormalCompletion43 = (_step43 = _iterator43.next()).done); _iteratorNormalCompletion43 = true) {
                    var s = _step43.value;
                    var _t22 = this.edge.get(s);void 0 !== _t22 && _t22.delete(e);
                  }
                } catch (err) {
                  _didIteratorError43 = true;
                  _iteratorError43 = err;
                } finally {
                  try {
                    if (!_iteratorNormalCompletion43 && _iterator43.return) {
                      _iterator43.return();
                    }
                  } finally {
                    if (_didIteratorError43) {
                      throw _iteratorError43;
                    }
                  }
                }
              }this.edge.delete(e);
            }
          }
        }, {
          key: "removeNodes",
          value: function removeNodes(e) {
            e.forEach(this.removeNode, this);
          }
        }, {
          key: "nodes",
          value: function nodes() {
            return this.node.entries();
          }
        }, {
          key: Symbol.iterator,
          value: function value() {
            return this.node.keys();
          }
        }, {
          key: "nodeCount",
          value: function nodeCount() {
            return this.node.size;
          }
        }, {
          key: "hasNode",
          value: function hasNode(e) {
            return this.node.has(e);
          }
        }, {
          key: "getEdge",
          value: function getEdge(e, t) {
            var s = this.edge.get(e);if (void 0 !== s) {
              var _e20 = s.get(t);if (void 0 !== _e20) return _e20;
            }
          }
        }, {
          key: "addEdge",
          value: function addEdge(e, t, s) {
            this.node.has(e) || (this.edge.set(e, new Map()), this.node.set(e, new Map())), this.node.has(t) || (this.edge.set(t, new Map()), this.node.set(t, new Map()));var o = this.edge.get(e);if (void 0 !== o) {
              var d = o.get(t) || new Map();void 0 !== s && (d = new Map([].concat(_toConsumableArray(d), _toConsumableArray(s)))), o.set(t, d);var r = this.edge.get(t);void 0 !== r && r.set(e, d);
            }
          }
        }, {
          key: "removeEdge",
          value: function removeEdge(e, t) {
            var s = this.edge.get(e);if (void 0 !== s && s.has(t)) {
              s.delete(t);var o = this.edge.get(t);void 0 !== o && o !== s && o.delete(e);
            }
          }
        }, {
          key: "removeEdges",
          value: function removeEdges(e) {
            var _this26 = this;

            e.forEach(function (e) {
              return _this26.removeEdge(e[0], e[1]);
            }, this);
          }
        }, {
          key: "edges",
          value: /*#__PURE__*/regeneratorRuntime.mark(function edges() {
            for (var _len5 = arguments.length, e = Array(_len5), _key5 = 0; _key5 < _len5; _key5++) {
              e[_key5] = arguments[_key5];
            }

            var t, _iteratorNormalCompletion44, _didIteratorError44, _iteratorError44, _iterator44, _step44, s, _e21, _iteratorNormalCompletion45, _didIteratorError45, _iteratorError45, _iterator45, _step45, _ref23, _ref24, o, d;

            return regeneratorRuntime.wrap(function edges$(_context9) {
              while (1) {
                switch (_context9.prev = _context9.next) {
                  case 0:
                    t = new Set();
                    _iteratorNormalCompletion44 = true;
                    _didIteratorError44 = false;
                    _iteratorError44 = undefined;
                    _context9.prev = 4;
                    _iterator44 = (e.length > 0 ? e : this.edge.keys())[Symbol.iterator]();

                  case 6:
                    if (_iteratorNormalCompletion44 = (_step44 = _iterator44.next()).done) {
                      _context9.next = 45;
                      break;
                    }

                    s = _step44.value;
                    _e21 = this.edge.get(s);

                    if (!(void 0 !== _e21)) {
                      _context9.next = 42;
                      break;
                    }

                    _iteratorNormalCompletion45 = true;
                    _didIteratorError45 = false;
                    _iteratorError45 = undefined;
                    _context9.prev = 13;
                    _iterator45 = _e21[Symbol.iterator]();

                  case 15:
                    if (_iteratorNormalCompletion45 = (_step45 = _iterator45.next()).done) {
                      _context9.next = 27;
                      break;
                    }

                    _ref23 = _step45.value;
                    _ref24 = _slicedToArray(_ref23, 2);
                    o = _ref24[0];
                    d = _ref24[1];
                    _context9.t0 = t.has(o);

                    if (_context9.t0) {
                      _context9.next = 24;
                      break;
                    }

                    _context9.next = 24;
                    return [s, o, d];

                  case 24:
                    _iteratorNormalCompletion45 = true;
                    _context9.next = 15;
                    break;

                  case 27:
                    _context9.next = 33;
                    break;

                  case 29:
                    _context9.prev = 29;
                    _context9.t1 = _context9["catch"](13);
                    _didIteratorError45 = true;
                    _iteratorError45 = _context9.t1;

                  case 33:
                    _context9.prev = 33;
                    _context9.prev = 34;

                    if (!_iteratorNormalCompletion45 && _iterator45.return) {
                      _iterator45.return();
                    }

                  case 36:
                    _context9.prev = 36;

                    if (!_didIteratorError45) {
                      _context9.next = 39;
                      break;
                    }

                    throw _iteratorError45;

                  case 39:
                    return _context9.finish(36);

                  case 40:
                    return _context9.finish(33);

                  case 41:
                    t.add(s);

                  case 42:
                    _iteratorNormalCompletion44 = true;
                    _context9.next = 6;
                    break;

                  case 45:
                    _context9.next = 51;
                    break;

                  case 47:
                    _context9.prev = 47;
                    _context9.t2 = _context9["catch"](4);
                    _didIteratorError44 = true;
                    _iteratorError44 = _context9.t2;

                  case 51:
                    _context9.prev = 51;
                    _context9.prev = 52;

                    if (!_iteratorNormalCompletion44 && _iterator44.return) {
                      _iterator44.return();
                    }

                  case 54:
                    _context9.prev = 54;

                    if (!_didIteratorError44) {
                      _context9.next = 57;
                      break;
                    }

                    throw _iteratorError44;

                  case 57:
                    return _context9.finish(54);

                  case 58:
                    return _context9.finish(51);

                  case 59:
                  case "end":
                    return _context9.stop();
                }
              }
            }, edges, this, [[4, 47, 51, 59], [13, 29, 33, 41], [34,, 36, 40], [52,, 54, 58]]);
          })
        }, {
          key: "edgeCount",
          value: function edgeCount(e) {
            var t = 0;var _iteratorNormalCompletion46 = true;
            var _didIteratorError46 = false;
            var _iteratorError46 = undefined;

            try {
              for (var _iterator46 = this.degreeIter(e)[Symbol.iterator](), _step46; !(_iteratorNormalCompletion46 = (_step46 = _iterator46.next()).done); _iteratorNormalCompletion46 = true) {
                var _ref25 = _step46.value;

                var _ref26 = _slicedToArray(_ref25, 2);

                var s = _ref26[1];
                t += s || 0;
              }
            } catch (err) {
              _didIteratorError46 = true;
              _iteratorError46 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion46 && _iterator46.return) {
                  _iterator46.return();
                }
              } finally {
                if (_didIteratorError46) {
                  throw _iteratorError46;
                }
              }
            }

            return t /= 2, void 0 === e ? Math.floor(t) : t;
          }
        }, {
          key: "hasEdge",
          value: function hasEdge(e, t) {
            var s = this.edge.get(e);return void 0 !== s && s.has(t);
          }
        }, {
          key: "neighbors",
          value: function neighbors(e) {
            var t = this.edge.get(e);if (void 0 !== t) return t.keys();
          }
        }, {
          key: "adjacency",
          value: function adjacency() {
            return this.edge.entries();
          }
        }, {
          key: "degree",
          value: function degree(e, t) {
            var s = this.edge.get(e);if (void 0 !== s) {
              if (void 0 === t) return s.size + +s.has(e);{
                var o = 0;if (s.forEach(function (e) {
                  var s = void 0 !== e ? e.get(t) : void 0;o += +(void 0 !== s ? s : 1);
                }), s.has(e)) {
                  var d = s.get(e)[t],
                      r = "number" == typeof d ? d : 0;o += +(void 0 !== r ? r : 1);
                }return o;
              }
            }
          }
        }, {
          key: "degreeIter",
          value: /*#__PURE__*/regeneratorRuntime.mark(function degreeIter(e) {
            var _iteratorNormalCompletion47, _didIteratorError47, _iteratorError47, _iterator47, _step47, _ref27, _ref28, t;

            return regeneratorRuntime.wrap(function degreeIter$(_context10) {
              while (1) {
                switch (_context10.prev = _context10.next) {
                  case 0:
                    _iteratorNormalCompletion47 = true;
                    _didIteratorError47 = false;
                    _iteratorError47 = undefined;
                    _context10.prev = 3;
                    _iterator47 = this.nodes()[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion47 = (_step47 = _iterator47.next()).done) {
                      _context10.next = 14;
                      break;
                    }

                    _ref27 = _step47.value;
                    _ref28 = _slicedToArray(_ref27, 1);
                    t = _ref28[0];
                    _context10.next = 11;
                    return [t, this.degree(t, e)];

                  case 11:
                    _iteratorNormalCompletion47 = true;
                    _context10.next = 5;
                    break;

                  case 14:
                    _context10.next = 20;
                    break;

                  case 16:
                    _context10.prev = 16;
                    _context10.t0 = _context10["catch"](3);
                    _didIteratorError47 = true;
                    _iteratorError47 = _context10.t0;

                  case 20:
                    _context10.prev = 20;
                    _context10.prev = 21;

                    if (!_iteratorNormalCompletion47 && _iterator47.return) {
                      _iterator47.return();
                    }

                  case 23:
                    _context10.prev = 23;

                    if (!_didIteratorError47) {
                      _context10.next = 26;
                      break;
                    }

                    throw _iteratorError47;

                  case 26:
                    return _context10.finish(23);

                  case 27:
                    return _context10.finish(20);

                  case 28:
                  case "end":
                    return _context10.stop();
                }
              }
            }, degreeIter, this, [[3, 16, 20, 28], [21,, 23, 27]]);
          })
        }, {
          key: "degreeMap",
          value: function degreeMap(e) {
            return new Map(this.degreeIter(e));
          }
        }, {
          key: "clear",
          value: function clear() {
            this.edge.clear(), this.node.clear(), this.graph = new Map();
          }
        }, {
          key: "copy",
          value: function copy() {
            return ts_deepcopy_1.default(this);
          }
        }, {
          key: "addPath",
          value: function addPath(e, t) {
            var s = Array.from(e);for (var _e22 = 0; _e22 < s.length - 1; _e22++) {
              this.addEdge(s[_e22], s[_e22 + 1], t);
            }
          }
        }, {
          key: "addCycle",
          value: function addCycle(e, t) {
            this.addPath(e, t);var s = Array.from(e);this.addEdge(s[s.length - 1], s[0], t);
          }
        }, {
          key: "isEmpty",
          get: function get() {
            return this.node.size > 0;
          }
        }, {
          key: "length",
          get: function get() {
            return this.nodeCount();
          }
        }], [{
          key: "fromEdges",
          value: function fromEdges(e, t) {
            var s = new Graph(t);var _iteratorNormalCompletion48 = true;
            var _didIteratorError48 = false;
            var _iteratorError48 = undefined;

            try {
              for (var _iterator48 = e[Symbol.iterator](), _step48; !(_iteratorNormalCompletion48 = (_step48 = _iterator48.next()).done); _iteratorNormalCompletion48 = true) {
                var _ref29 = _step48.value;

                var _ref30 = _slicedToArray(_ref29, 3);

                var _t23 = _ref30[0];
                var o = _ref30[1];
                var d = _ref30[2];
                s.addEdge(_t23, o, d);
              }
            } catch (err) {
              _didIteratorError48 = true;
              _iteratorError48 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion48 && _iterator48.return) {
                  _iterator48.return();
                }
              } finally {
                if (_didIteratorError48) {
                  throw _iteratorError48;
                }
              }
            }

            return s;
          }
        }, {
          key: "fromAdjacency",
          value: function fromAdjacency(e, t) {
            var s = new Graph(t);var _iteratorNormalCompletion49 = true;
            var _didIteratorError49 = false;
            var _iteratorError49 = undefined;

            try {
              for (var _iterator49 = e[Symbol.iterator](), _step49; !(_iteratorNormalCompletion49 = (_step49 = _iterator49.next()).done); _iteratorNormalCompletion49 = true) {
                var _ref31 = _step49.value;

                var _ref32 = _slicedToArray(_ref31, 2);

                var _t24 = _ref32[0];
                var o = _ref32[1];
                var _iteratorNormalCompletion50 = true;
                var _didIteratorError50 = false;
                var _iteratorError50 = undefined;

                try {
                  for (var _iterator50 = o[Symbol.iterator](), _step50; !(_iteratorNormalCompletion50 = (_step50 = _iterator50.next()).done); _iteratorNormalCompletion50 = true) {
                    var _ref33 = _step50.value;

                    var _ref34 = _slicedToArray(_ref33, 2);

                    var _e23 = _ref34[0];
                    var d = _ref34[1];
                    s.addEdge(_t24, _e23, d);
                  }
                } catch (err) {
                  _didIteratorError50 = true;
                  _iteratorError50 = err;
                } finally {
                  try {
                    if (!_iteratorNormalCompletion50 && _iterator50.return) {
                      _iterator50.return();
                    }
                  } finally {
                    if (_didIteratorError50) {
                      throw _iteratorError50;
                    }
                  }
                }
              }
            } catch (err) {
              _didIteratorError49 = true;
              _iteratorError49 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion49 && _iterator49.return) {
                  _iterator49.return();
                }
              } finally {
                if (_didIteratorError49) {
                  throw _iteratorError49;
                }
              }
            }

            return s;
          }
        }, {
          key: "fromNeighbors",
          value: function fromNeighbors(e, t) {
            var s = new Graph(t);return e.forEach(function (e, t) {
              e.forEach(function (e) {
                return s.addEdge(t, e);
              });
            }), s;
          }
        }]);

        return Graph;
      }();

      exports.Graph = Graph;
    }, { "ts-deepcopy": 67 }], 67: [function (require, module, exports) {
      !function (e, t) {
        if ("object" == (typeof exports === "undefined" ? "undefined" : _typeof2(exports)) && "object" == (typeof module === "undefined" ? "undefined" : _typeof2(module))) module.exports = t();else if ("function" == typeof define && define.amd) define([], t);else {
          var r = t();for (var n in r) {
            ("object" == (typeof exports === "undefined" ? "undefined" : _typeof2(exports)) ? exports : e)[n] = r[n];
          }
        }
      }(this, function () {
        return function (e) {
          function t(n) {
            if (r[n]) return r[n].exports;var o = r[n] = { i: n, l: !1, exports: {} };return e[n].call(o.exports, o, o.exports, t), o.l = !0, o.exports;
          }var r = {};return t.m = e, t.c = r, t.i = function (e) {
            return e;
          }, t.d = function (e, r, n) {
            t.o(e, r) || Object.defineProperty(e, r, { configurable: !1, enumerable: !0, get: n });
          }, t.n = function (e) {
            var r = e && e.__esModule ? function () {
              return e.default;
            } : function () {
              return e;
            };return t.d(r, "a", r), r;
          }, t.o = function (e, t) {
            return Object.prototype.hasOwnProperty.call(e, t);
          }, t.p = "", t(t.s = 1);
        }([function (e, t, r) {
          "use strict";
          var n = this && this.__assign || Object.assign || function (e) {
            for (var t, r = 1, n = arguments.length; r < n; r++) {
              t = arguments[r];for (var o in t) {
                Object.prototype.hasOwnProperty.call(t, o) && (e[o] = t[o]);
              }
            }return e;
          };Object.defineProperty(t, "__esModule", { value: !0 }), t.default = function (e) {
            return o.execute(e);
          };var o;(u = o || (o = {})).execute = function (e) {
            var t;return null === e ? t = e : Array.isArray(e) ? (t = [], e.forEach(function (e, r, n) {
              t.push(e);
            }), t.forEach(function (e) {
              ("object" == (typeof e === "undefined" ? "undefined" : _typeof2(e)) && e !== {} || Array.isArray(e)) && (e = u.execute(e));
            })) : "object" == (typeof e === "undefined" ? "undefined" : _typeof2(e)) ? (t = n({}, e), Object.keys(t).forEach(function (e) {
              "object" == _typeof2(t[e]) && (t[e] = u.execute(t[e]));
            })) : t = e, t;
          };var u;
        }, function (e, t, r) {
          e.exports = r(0);
        }]);
      });
    }, {}], 68: [function (require, module, exports) {
      "function" == typeof Object.create ? module.exports = function (t, e) {
        t.super_ = e, t.prototype = Object.create(e.prototype, { constructor: { value: t, enumerable: !1, writable: !0, configurable: !0 } });
      } : module.exports = function (t, e) {
        t.super_ = e;var o = function o() {};o.prototype = e.prototype, t.prototype = new o(), t.prototype.constructor = t;
      };
    }, {}], 69: [function (require, module, exports) {
      module.exports = function (o) {
        return o && "object" == (typeof o === "undefined" ? "undefined" : _typeof2(o)) && "function" == typeof o.copy && "function" == typeof o.fill && "function" == typeof o.readUInt8;
      };
    }, {}], 70: [function (require, module, exports) {
      (function (process, global) {
        var formatRegExp = /%[sdj%]/g;exports.format = function (e) {
          if (!isString(e)) {
            for (var r = [], t = 0; t < arguments.length; t++) {
              r.push(inspect(arguments[t]));
            }return r.join(" ");
          }t = 1;for (var n = arguments, i = n.length, o = String(e).replace(formatRegExp, function (e) {
            if ("%%" === e) return "%";if (t >= i) return e;switch (e) {case "%s":
                return String(n[t++]);case "%d":
                return Number(n[t++]);case "%j":
                try {
                  return JSON.stringify(n[t++]);
                } catch (e) {
                  return "[Circular]";
                }default:
                return e;}
          }), s = n[t]; t < i; s = n[++t]) {
            isNull(s) || !isObject(s) ? o += " " + s : o += " " + inspect(s);
          }return o;
        }, exports.deprecate = function (e, r) {
          if (isUndefined(global.process)) return function () {
            return exports.deprecate(e, r).apply(this, arguments);
          };if (!0 === process.noDeprecation) return e;var t = !1;return function () {
            if (!t) {
              if (process.throwDeprecation) throw new Error(r);process.traceDeprecation ? console.trace(r) : console.error(r), t = !0;
            }return e.apply(this, arguments);
          };
        };var debugEnviron,
            debugs = {};exports.debuglog = function (e) {
          if (isUndefined(debugEnviron) && (debugEnviron = process.env.NODE_DEBUG || ""), e = e.toUpperCase(), !debugs[e]) if (new RegExp("\\b" + e + "\\b", "i").test(debugEnviron)) {
            var r = process.pid;debugs[e] = function () {
              var t = exports.format.apply(exports, arguments);console.error("%s %d: %s", e, r, t);
            };
          } else debugs[e] = function () {};return debugs[e];
        };function inspect(e, r) {
          var t = { seen: [], stylize: stylizeNoColor };return arguments.length >= 3 && (t.depth = arguments[2]), arguments.length >= 4 && (t.colors = arguments[3]), isBoolean(r) ? t.showHidden = r : r && exports._extend(t, r), isUndefined(t.showHidden) && (t.showHidden = !1), isUndefined(t.depth) && (t.depth = 2), isUndefined(t.colors) && (t.colors = !1), isUndefined(t.customInspect) && (t.customInspect = !0), t.colors && (t.stylize = stylizeWithColor), formatValue(t, e, t.depth);
        }exports.inspect = inspect, inspect.colors = { bold: [1, 22], italic: [3, 23], underline: [4, 24], inverse: [7, 27], white: [37, 39], grey: [90, 39], black: [30, 39], blue: [34, 39], cyan: [36, 39], green: [32, 39], magenta: [35, 39], red: [31, 39], yellow: [33, 39] }, inspect.styles = { special: "cyan", number: "yellow", boolean: "yellow", undefined: "grey", null: "bold", string: "green", date: "magenta", regexp: "red" };function stylizeWithColor(e, r) {
          var t = inspect.styles[r];return t ? "[" + inspect.colors[t][0] + "m" + e + "[" + inspect.colors[t][1] + "m" : e;
        }function stylizeNoColor(e, r) {
          return e;
        }function arrayToHash(e) {
          var r = {};return e.forEach(function (e, t) {
            r[e] = !0;
          }), r;
        }function formatValue(e, r, t) {
          if (e.customInspect && r && isFunction(r.inspect) && r.inspect !== exports.inspect && (!r.constructor || r.constructor.prototype !== r)) {
            var n = r.inspect(t, e);return isString(n) || (n = formatValue(e, n, t)), n;
          }var i = formatPrimitive(e, r);if (i) return i;var o = Object.keys(r),
              s = arrayToHash(o);if (e.showHidden && (o = Object.getOwnPropertyNames(r)), isError(r) && (o.indexOf("message") >= 0 || o.indexOf("description") >= 0)) return formatError(r);if (0 === o.length) {
            if (isFunction(r)) {
              var u = r.name ? ": " + r.name : "";return e.stylize("[Function" + u + "]", "special");
            }if (isRegExp(r)) return e.stylize(RegExp.prototype.toString.call(r), "regexp");if (isDate(r)) return e.stylize(Date.prototype.toString.call(r), "date");if (isError(r)) return formatError(r);
          }var c = "",
              a = !1,
              l = ["{", "}"];if (isArray(r) && (a = !0, l = ["[", "]"]), isFunction(r)) {
            c = " [Function" + (r.name ? ": " + r.name : "") + "]";
          }if (isRegExp(r) && (c = " " + RegExp.prototype.toString.call(r)), isDate(r) && (c = " " + Date.prototype.toUTCString.call(r)), isError(r) && (c = " " + formatError(r)), 0 === o.length && (!a || 0 == r.length)) return l[0] + c + l[1];if (t < 0) return isRegExp(r) ? e.stylize(RegExp.prototype.toString.call(r), "regexp") : e.stylize("[Object]", "special");e.seen.push(r);var p;return p = a ? formatArray(e, r, t, s, o) : o.map(function (n) {
            return formatProperty(e, r, t, s, n, a);
          }), e.seen.pop(), reduceToSingleString(p, c, l);
        }function formatPrimitive(e, r) {
          if (isUndefined(r)) return e.stylize("undefined", "undefined");if (isString(r)) {
            var t = "'" + JSON.stringify(r).replace(/^"|"$/g, "").replace(/'/g, "\\'").replace(/\\"/g, '"') + "'";return e.stylize(t, "string");
          }return isNumber(r) ? e.stylize("" + r, "number") : isBoolean(r) ? e.stylize("" + r, "boolean") : isNull(r) ? e.stylize("null", "null") : void 0;
        }function formatError(e) {
          return "[" + Error.prototype.toString.call(e) + "]";
        }function formatArray(e, r, t, n, i) {
          for (var o = [], s = 0, u = r.length; s < u; ++s) {
            hasOwnProperty(r, String(s)) ? o.push(formatProperty(e, r, t, n, String(s), !0)) : o.push("");
          }return i.forEach(function (i) {
            i.match(/^\d+$/) || o.push(formatProperty(e, r, t, n, i, !0));
          }), o;
        }function formatProperty(e, r, t, n, i, o) {
          var s, u, c;if ((c = Object.getOwnPropertyDescriptor(r, i) || { value: r[i] }).get ? u = c.set ? e.stylize("[Getter/Setter]", "special") : e.stylize("[Getter]", "special") : c.set && (u = e.stylize("[Setter]", "special")), hasOwnProperty(n, i) || (s = "[" + i + "]"), u || (e.seen.indexOf(c.value) < 0 ? (u = isNull(t) ? formatValue(e, c.value, null) : formatValue(e, c.value, t - 1)).indexOf("\n") > -1 && (u = o ? u.split("\n").map(function (e) {
            return "  " + e;
          }).join("\n").substr(2) : "\n" + u.split("\n").map(function (e) {
            return "   " + e;
          }).join("\n")) : u = e.stylize("[Circular]", "special")), isUndefined(s)) {
            if (o && i.match(/^\d+$/)) return u;(s = JSON.stringify("" + i)).match(/^"([a-zA-Z_][a-zA-Z_0-9]*)"$/) ? (s = s.substr(1, s.length - 2), s = e.stylize(s, "name")) : (s = s.replace(/'/g, "\\'").replace(/\\"/g, '"').replace(/(^"|"$)/g, "'"), s = e.stylize(s, "string"));
          }return s + ": " + u;
        }function reduceToSingleString(e, r, t) {
          return e.reduce(function (e, r) {
            return 0, r.indexOf("\n") >= 0 && 0, e + r.replace(/\u001b\[\d\d?m/g, "").length + 1;
          }, 0) > 60 ? t[0] + ("" === r ? "" : r + "\n ") + " " + e.join(",\n  ") + " " + t[1] : t[0] + r + " " + e.join(", ") + " " + t[1];
        }function isArray(e) {
          return Array.isArray(e);
        }exports.isArray = isArray;function isBoolean(e) {
          return "boolean" == typeof e;
        }exports.isBoolean = isBoolean;function isNull(e) {
          return null === e;
        }exports.isNull = isNull;function isNullOrUndefined(e) {
          return null == e;
        }exports.isNullOrUndefined = isNullOrUndefined;function isNumber(e) {
          return "number" == typeof e;
        }exports.isNumber = isNumber;function isString(e) {
          return "string" == typeof e;
        }exports.isString = isString;function isSymbol(e) {
          return "symbol" == (typeof e === "undefined" ? "undefined" : _typeof2(e));
        }exports.isSymbol = isSymbol;function isUndefined(e) {
          return void 0 === e;
        }exports.isUndefined = isUndefined;function isRegExp(e) {
          return isObject(e) && "[object RegExp]" === objectToString(e);
        }exports.isRegExp = isRegExp;function isObject(e) {
          return "object" == (typeof e === "undefined" ? "undefined" : _typeof2(e)) && null !== e;
        }exports.isObject = isObject;function isDate(e) {
          return isObject(e) && "[object Date]" === objectToString(e);
        }exports.isDate = isDate;function isError(e) {
          return isObject(e) && ("[object Error]" === objectToString(e) || e instanceof Error);
        }exports.isError = isError;function isFunction(e) {
          return "function" == typeof e;
        }exports.isFunction = isFunction;function isPrimitive(e) {
          return null === e || "boolean" == typeof e || "number" == typeof e || "string" == typeof e || "symbol" == (typeof e === "undefined" ? "undefined" : _typeof2(e)) || void 0 === e;
        }exports.isPrimitive = isPrimitive, exports.isBuffer = require("./support/isBuffer");function objectToString(e) {
          return Object.prototype.toString.call(e);
        }function pad(e) {
          return e < 10 ? "0" + e.toString(10) : e.toString(10);
        }var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];function timestamp() {
          var e = new Date(),
              r = [pad(e.getHours()), pad(e.getMinutes()), pad(e.getSeconds())].join(":");return [e.getDate(), months[e.getMonth()], r].join(" ");
        }exports.log = function () {
          console.log("%s - %s", timestamp(), exports.format.apply(exports, arguments));
        }, exports.inherits = require("inherits"), exports._extend = function (e, r) {
          if (!r || !isObject(r)) return e;for (var t = Object.keys(r), n = t.length; n--;) {
            e[t[n]] = r[t[n]];
          }return e;
        };function hasOwnProperty(e, r) {
          return Object.prototype.hasOwnProperty.call(e, r);
        }
      }).call(this, require('_process'), typeof global !== "undefined" ? global : typeof self !== "undefined" ? self : typeof window !== "undefined" ? window : {});
    }, { "./support/isBuffer": 69, "_process": 23, "inherits": 68 }], 71: [function (require, module, exports) {
      var v1 = require("./v1"),
          v4 = require("./v4"),
          uuid = v4;uuid.v1 = v1, uuid.v4 = v4, module.exports = uuid;
    }, { "./v1": 74, "./v4": 75 }], 72: [function (require, module, exports) {
      for (var byteToHex = [], i = 0; i < 256; ++i) {
        byteToHex[i] = (i + 256).toString(16).substr(1);
      }function bytesToUuid(e, t) {
        var o = t || 0,
            i = byteToHex;return i[e[o++]] + i[e[o++]] + i[e[o++]] + i[e[o++]] + "-" + i[e[o++]] + i[e[o++]] + "-" + i[e[o++]] + i[e[o++]] + "-" + i[e[o++]] + i[e[o++]] + "-" + i[e[o++]] + i[e[o++]] + i[e[o++]] + i[e[o++]] + i[e[o++]] + i[e[o++]];
      }module.exports = bytesToUuid;
    }, {}], 73: [function (require, module, exports) {
      (function (global) {
        var rng,
            crypto = global.crypto || global.msCrypto;if (crypto && crypto.getRandomValues) {
          var rnds8 = new Uint8Array(16);rng = function rng() {
            return crypto.getRandomValues(rnds8), rnds8;
          };
        }if (!rng) {
          var rnds = new Array(16);rng = function rng() {
            for (var r, n = 0; n < 16; n++) {
              0 == (3 & n) && (r = 4294967296 * Math.random()), rnds[n] = r >>> ((3 & n) << 3) & 255;
            }return rnds;
          };
        }module.exports = rng;
      }).call(this, typeof global !== "undefined" ? global : typeof self !== "undefined" ? self : typeof window !== "undefined" ? window : {});
    }, {}], 74: [function (require, module, exports) {
      var rng = require("./lib/rng"),
          bytesToUuid = require("./lib/bytesToUuid"),
          _seedBytes = rng(),
          _nodeId = [1 | _seedBytes[0], _seedBytes[1], _seedBytes[2], _seedBytes[3], _seedBytes[4], _seedBytes[5]],
          _clockseq = 16383 & (_seedBytes[6] << 8 | _seedBytes[7]),
          _lastMSecs = 0,
          _lastNSecs = 0;function v1(e, s, t) {
        var c = s && t || 0,
            d = s || [],
            o = void 0 !== (e = e || {}).clockseq ? e.clockseq : _clockseq,
            r = void 0 !== e.msecs ? e.msecs : new Date().getTime(),
            _ = void 0 !== e.nsecs ? e.nsecs : _lastNSecs + 1,
            a = r - _lastMSecs + (_ - _lastNSecs) / 1e4;if (a < 0 && void 0 === e.clockseq && (o = o + 1 & 16383), (a < 0 || r > _lastMSecs) && void 0 === e.nsecs && (_ = 0), _ >= 1e4) throw new Error("uuid.v1(): Can't create more than 10M uuids/sec");_lastMSecs = r, _lastNSecs = _, _clockseq = o;var i = (1e4 * (268435455 & (r += 122192928e5)) + _) % 4294967296;d[c++] = i >>> 24 & 255, d[c++] = i >>> 16 & 255, d[c++] = i >>> 8 & 255, d[c++] = 255 & i;var l = r / 4294967296 * 1e4 & 268435455;d[c++] = l >>> 8 & 255, d[c++] = 255 & l, d[c++] = l >>> 24 & 15 | 16, d[c++] = l >>> 16 & 255, d[c++] = o >>> 8 | 128, d[c++] = 255 & o;for (var n = e.node || _nodeId, v = 0; v < 6; ++v) {
          d[c + v] = n[v];
        }return s || bytesToUuid(d);
      }module.exports = v1;
    }, { "./lib/bytesToUuid": 72, "./lib/rng": 73 }], 75: [function (require, module, exports) {
      var rng = require("./lib/rng"),
          bytesToUuid = require("./lib/bytesToUuid");function v4(r, n, e) {
        var i = n && e || 0;"string" == typeof r && (n = "binary" == r ? new Array(16) : null, r = null);var u = (r = r || {}).random || (r.rng || rng)();if (u[6] = 15 & u[6] | 64, u[8] = 63 & u[8] | 128, n) for (var o = 0; o < 16; ++o) {
          n[i + o] = u[o];
        }return n || bytesToUuid(u);
      }module.exports = v4;
    }, { "./lib/bytesToUuid": 72, "./lib/rng": 73 }], 76: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          HistogramManager_1 = require("./Sketches/Managers/HistogramManager");
      var EventManager = function () {
        function EventManager() {
          _classCallCheck(this, EventManager);
        }

        _createClass(EventManager, null, [{
          key: "publish",
          value: function publish(e) {
            var a = EventManager.internalEvents.get(e.name),
                t = a ? a.topic : "events.start",
                n = { association: a ? a.name : e.name, timestamp: e.timestamp };pubsub.publishSync(t, n);
          }
        }]);

        return EventManager;
      }();

      EventManager.internalEvents = new Map([["sdk-launch", { name: "sdk_launch", topic: HistogramManager_1.Topic.eventsStart }], ["app-active", { name: "app_active", topic: HistogramManager_1.Topic.eventsStart }], ["app-inactive", { name: "app_active", topic: HistogramManager_1.Topic.eventsEnd }]]), exports.EventManager = EventManager;
    }, { "./Sketches/Managers/HistogramManager": 88, "pubsub-js": 24 }], 77: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          luxon_1 = require("luxon");
      var Feature = function () {
        function Feature(e, t, s) {
          _classCallCheck(this, Feature);

          this.created = luxon_1.DateTime.local().toISO(), this.type = e, this.value = t, this.association = s;
        }

        _createClass(Feature, [{
          key: "getVector",
          value: function getVector() {
            switch (this.type) {case Feature.Type.double:case Feature.Type.int:case Feature.Type.boolean:
                var e = this.value;if (void 0 !== e) return e instanceof Array ? e.map(function (e) {
                  return e;
                }) : [e];break;case Feature.Type.string:
                return;}
          }
        }]);

        return Feature;
      }();

      exports.Feature = Feature, function (e) {
        var t = void 0;(s = t = e.Type || (e.Type = {})).int = "int", s.double = "double", s.string = "string", s.boolean = "boolean";var s;e.Publisher = function () {
          function _class3() {
            _classCallCheck(this, _class3);
          }

          _createClass(_class3, [{
            key: "publish",
            value: function publish(e, t) {
              var _iteratorNormalCompletion51 = true;
              var _didIteratorError51 = false;
              var _iteratorError51 = undefined;

              try {
                for (var _iterator51 = t[Symbol.iterator](), _step51; !(_iteratorNormalCompletion51 = (_step51 = _iterator51.next()).done); _iteratorNormalCompletion51 = true) {
                  var _ref35 = _step51.value;

                  var _ref36 = _slicedToArray(_ref35, 2);

                  var _s10 = _ref36[0];
                  var r = _ref36[1];
                  var _t25 = r();if (_t25) {
                    var _iteratorNormalCompletion52 = true;
                    var _didIteratorError52 = false;
                    var _iteratorError52 = undefined;

                    try {
                      for (var _iterator52 = _t25[Symbol.iterator](), _step52; !(_iteratorNormalCompletion52 = (_step52 = _iterator52.next()).done); _iteratorNormalCompletion52 = true) {
                        var _ref37 = _step52.value;

                        var _ref38 = _slicedToArray(_ref37, 2);

                        var _r3 = _ref38[0];
                        var o = _ref38[1];
                        var _t26 = ["features", e, _s10, _r3].join(".");pubsub.publishSync(_t26, o);
                      }
                    } catch (err) {
                      _didIteratorError52 = true;
                      _iteratorError52 = err;
                    } finally {
                      try {
                        if (!_iteratorNormalCompletion52 && _iterator52.return) {
                          _iterator52.return();
                        }
                      } finally {
                        if (_didIteratorError52) {
                          throw _iteratorError52;
                        }
                      }
                    }
                  }
                }
              } catch (err) {
                _didIteratorError51 = true;
                _iteratorError51 = err;
              } finally {
                try {
                  if (!_iteratorNormalCompletion51 && _iterator51.return) {
                    _iterator51.return();
                  }
                } finally {
                  if (_didIteratorError51) {
                    throw _iteratorError51;
                  }
                }
              }
            }
          }]);

          return _class3;
        }();
      }(Feature = exports.Feature || (exports.Feature = {}));
    }, { "luxon": 22, "pubsub-js": 24 }], 78: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          rug = require("textile-rug"),
          textile_needlepoint_1 = require("textile-needlepoint");
      var GPSManager = function (_textile_needlepoint_) {
        _inherits(GPSManager, _textile_needlepoint_);

        _createClass(GPSManager, null, [{
          key: "fromJSON",
          value: function fromJSON(e) {
            try {
              return _get(GPSManager.__proto__ || Object.getPrototypeOf(GPSManager), "_fromJSON", this).call(this, GPSManager, e);
            } catch (e) {
              return rug.log(e.toString(), "Error parsing GPS.Manager"), new GPSManager();
            }
          }
        }]);

        function GPSManager(e) {
          var _this27;

          _classCallCheck(this, GPSManager);

          (_this27 = _possibleConstructorReturn(this, (GPSManager.__proto__ || Object.getPrototypeOf(GPSManager)).call(this, e)), _this27), pubsub.subscribe("places.merge", function (e, r) {
            _this27.handleMerge(r.updated, r.removed);
          }), pubsub.subscribe("places.remove", function (e, r) {
            _this27.handleRemove(r);
          });return _this27;
        }

        _createClass(GPSManager, [{
          key: "publish",
          value: function publish(e, r) {
            pubsub.publishSync(e, r);
          }
        }]);

        return GPSManager;
      }(textile_needlepoint_1.GPS.Manager);

      exports.GPSManager = GPSManager;
    }, { "pubsub-js": 24, "textile-needlepoint": 33, "textile-rug": 57 }], 79: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          save_1 = require("./save"),
          stream_1 = require("./stream"),
          textile_needlepoint_1 = require("textile-needlepoint"),
          GPSManager_1 = require("./Locations/GPSManager"),
          textile_places_1 = require("textile-places"),
          TagsManager_1 = require("./Sketches/Managers/TagsManager"),
          CyclesManager_1 = require("./Sketches/Managers/CyclesManager"),
          TransitionsManager_1 = require("./Sketches/Managers/TransitionsManager"),
          Tick_1 = require("./Tick"),
          CircularHistograms_1 = require("./Sketches/Managers/CircularHistograms"),
          LinearHistograms_1 = require("./Sketches/Managers/LinearHistograms"),
          StateManager_1 = require("./StateManager"),
          EventManager_1 = require("./EventManager"),
          ModelManager_1 = require("./Models/Managers/ModelManager");
      var Loom = function () {
        function Loom(e) {
          var _this28 = this;

          _classCallCheck(this, Loom);

          this.features = new Map(), this.gpsManager = e.gpsManager ? GPSManager_1.GPSManager.fromJSON(e.gpsManager) : new GPSManager_1.GPSManager(), this.wifiManager = e.wifiManager ? textile_needlepoint_1.WiFi.Manager.fromJSON(e.wifiManager) : new textile_needlepoint_1.WiFi.Manager(), this.wifiVisits = e.wifiVisits ? textile_needlepoint_1.WiFi.Visits.fromJSON(e.wifiVisits) : new textile_needlepoint_1.WiFi.Visits(), this.stateManager = e.stateManager ? StateManager_1.StateManager.fromJSON(e.stateManager) : new StateManager_1.StateManager(), this.places = e.places ? textile_places_1.Places.Manager.fromJSON(e.places) : new textile_places_1.Places.Manager([]), this.transitions = e.transitions ? TransitionsManager_1.TransitionsManager.fromJSON(e.transitions) : new TransitionsManager_1.TransitionsManager([]), this.tags = e.tags ? TagsManager_1.TagsManager.fromJSON(e.tags) : new TagsManager_1.TagsManager([]), this.cycles = e.cycles ? CyclesManager_1.CyclesManager.fromJSON(e.cycles) : new CyclesManager_1.CyclesManager([]), this.circularHistograms = e.circularHistograms ? CircularHistograms_1.CircularHistograms.fromJSON(e.circularHistograms) : new CircularHistograms_1.CircularHistograms(new Map()), this.linearHistograms = e.linearHistograms ? LinearHistograms_1.LinearHistograms.fromJSON(e.linearHistograms) : new LinearHistograms_1.LinearHistograms(new Map()), this.models = new ModelManager_1.ModelManager(), pubsub.subscribe("features", function (e, a) {
            var t = e.split(".").slice(1).join(".");_this28.features.set(t, a);
          });
        }

        _createClass(Loom, [{
          key: "updateWith",
          value: function updateWith(e) {
            var a = Tick_1.getTickFrom(e);a && this.update(a);
          }
        }, {
          key: "update",
          value: function update(e) {
            switch (e.type) {case Tick_1.TickType.silentPush:
                break;case Tick_1.TickType.gpsVisit:
                if (e.gpsVisit) {
                  var _a8 = this.places.add(e.gpsVisit);_a8 && this.gpsManager.add(e.gpsVisit, _a8);
                }break;case Tick_1.TickType.gpsRoute:
                e.gpsRoute && this.gpsManager.updateTrip(e.gpsRoute, e.activityRecords);break;case Tick_1.TickType.customEvent:
                e.customEvent && EventManager_1.EventManager.publish(e.customEvent);}var a = this.wifiVisits.update(e.wifiRecord);switch (a && this.wifiManager.add(a, a.bssid), e.batteryState.state) {case Tick_1.UIBatteryState.full:case Tick_1.UIBatteryState.charging:
                this.stateManager.update("charging", !0, e.batteryState.timestamp);break;case Tick_1.UIBatteryState.unplugged:case Tick_1.UIBatteryState.unknown:
                this.stateManager.update("charging", !1, e.batteryState.timestamp);}this.stateManager.generate("states"), this.gpsManager.publishCurrent(e.timestamp), this.wifiManager.publishCurrent(e.timestamp), this.models.update(this.features, this.gpsManager.association()), stream_1.default(this.features), this.features.clear(), save_1.default(this);
          }
        }]);

        return Loom;
      }();

      exports.default = Loom;
    }, { "./EventManager": 76, "./Locations/GPSManager": 78, "./Models/Managers/ModelManager": 82, "./Sketches/Managers/CircularHistograms": 86, "./Sketches/Managers/CyclesManager": 87, "./Sketches/Managers/LinearHistograms": 89, "./Sketches/Managers/TagsManager": 90, "./Sketches/Managers/TransitionsManager": 91, "./StateManager": 92, "./Tick": 93, "./save": 95, "./stream": 96, "pubsub-js": 24, "textile-needlepoint": 33, "textile-places": 42 }], 80: [function (require, module, exports) {
      module.exports = {
        "type": "sequence",
        "name": "textile_home_work",
        "features": ["dwelling_durations.ordered_sum.index", "transitions.outbound.rank", "transitions.inbound.rank", "arrivals_dow.seven_windows.proportions", "dwelling_sod.eight_windows.proportions"],
        "networks": [{
          "type": "linear",
          "name": "layer1",
          "inSize": 18,
          "outSize": 32,
          "weights": [0.08019611984491348, 0.14200910925865173, 0.08940020948648453, -0.9390773177146912, 0.6031938791275024, 0.6371695399284363, 0.7353546619415283, 0.6168614029884338, 0.6388221979141235, -1.0207661390304565, -0.8965324759483337, 0.02847667597234249, -0.2456042617559433, -0.4159899950027466, 2.076215982437134, -0.8014892339706421, 0.036500755697488785, -1.3350639343261719, 0.06799640506505966, 0.029871268197894096, 0.13256074488162994, 0.17923203110694885, 0.21857048571109772, 0.4208992123603821, 0.3432420790195465, 0.3288704752922058, 0.46504220366477966, 0.23457148671150208, 0.03540627285838127, 0.020391322672367096, -0.1175190731883049, -1.1286379098892212, 0.8294762372970581, 0.6899949312210083, -0.16967609524726868, -0.017666207626461983, -0.3604714870452881, -0.33807361125946045, -0.20699194073677063, -0.32786354422569275, -0.24170677363872528, -0.13040214776992798, -0.17984968423843384, -0.11439089477062225, -0.10459912568330765, -0.2598263621330261, -0.3700335621833801, -0.06180740147829056, 0.09366748481988907, 0.017294518649578094, -0.06654343754053116, 0.052275460213422775, -0.0709318220615387, -0.1848769336938858, 0.2526133358478546, 0.10394670069217682, 0.26568493247032166, 0.3784347474575043, 0.286379337310791, 0.19407422840595245, 0.2364846169948578, 0.12051618844270706, 0.27201202511787415, 0.28199461102485657, 0.08918838948011398, 0.18728724122047424, -0.2364574670791626, 0.4000357687473297, -0.22362232208251953, -0.2749291956424713, 0.13671450316905975, 0.0638670027256012, 0.3186017870903015, 0.24449294805526733, 0.08887691050767899, 0.25939491391181946, 0.17491494119167328, 0.19842645525932312, 0.17605486512184143, 0.10116825997829437, 0.22816859185695648, 0.13209562003612518, 0.06017373502254486, 0.03565564751625061, 0.06737906485795975, -0.2157912701368332, 0.16049332916736603, -1.0144975185394287, 0.052674550563097, -0.2008087933063507, 0.1154671162366867, 0.1949019432067871, -0.006175667978823185, 0.30291205644607544, 0.35833537578582764, 0.2705438733100891, 0.34319937229156494, 0.3105349540710449, 0.31634020805358887, 0.3114234507083893, -0.1285077929496765, -0.27592378854751587, -0.4218868017196655, -0.38272610306739807, -0.41967272758483887, 2.8923182487487793, -0.2600688338279724, 0.1479320079088211, -0.10439283400774002, -0.06387677043676376, 0.08812689781188965, -0.18520760536193848, 0.3527871370315552, 0.359171599149704, 0.37066641449928284, 0.3490019142627716, 0.46043628454208374, -0.13688766956329346, 0.4180845618247986, -0.3928487300872803, -0.5494825839996338, -0.4318516254425049, 0.014048674143850803, 1.4083410501480103, -0.8921287059783936, 0.23266127705574036, 0.07109086215496063, 0.05861049145460129, 0.056483250111341476, 0.05905772000551224, 0.4597957134246826, 0.4269278943538666, 0.432000070810318, 0.4296141266822815, 0.41749581694602966, 0.11523739248514175, -0.4018280804157257, -0.27855780720710754, 3.0391061305999756, -0.4450305700302124, -0.4911692142486572, -0.3423835337162018, -0.303290456533432, -0.2953663766384125, 0.0343138761818409, 0.191849485039711, 0.15865495800971985, -0.30101850628852844, -0.13520963490009308, -0.03213921934366226, -0.12711337208747864, -0.0429195761680603, -0.10444437712430954, -0.4434090852737427, 0.28578707575798035, -0.0026734028942883015, 0.13833248615264893, 0.17765603959560394, 0.08794108033180237, -4.093781471252441, -0.2112583965063095, -0.49150538444519043, 0.0333872064948082, 0.27310508489608765, 0.163499653339386, -0.16105768084526062, -0.14330467581748962, -0.1372436136007309, -0.052407994866371155, 0.02475127764046192, 0.018727915361523628, -0.17918890714645386, 0.6121798753738403, 0.0069161974824965, -1.7570674419403076, 0.758359432220459, -0.20968709886074066, -0.980109453201294, -0.019044045358896255, 0.2466733306646347, -0.29096561670303345, -0.3443967401981354, -0.1928083300590515, -0.05941489711403847, -0.2973873019218445, -0.2822960913181305, -0.2031894028186798, -0.2896725535392761, -0.2330753207206726, -0.09858826547861099, 0.3317802846431732, 0.22974830865859985, 0.12843488156795502, 0.13354527950286865, 0.179057314991951, -0.1234617680311203, 0.15002940595149994, 0.32348543405532837, -0.1396915465593338, -0.25355497002601624, -0.1624661087989807, -0.2965320348739624, -0.14765799045562744, -0.15912099182605743, -0.1584494560956955, -0.07591389864683151, -0.18601611256599426, -0.034762702882289886, -0.2702251970767975, -0.056362539529800415, 0.5435584783554077, 1.6181336641311646, -0.3392198383808136, -0.459099143743515, 0.2926428020000458, 0.11618764698505402, 0.2524750232696533, 0.05819065496325493, 0.15019382536411285, -0.06138154864311218, 0.40094050765037537, 0.2681683897972107, 0.3821355104446411, 0.4179965555667877, 0.3671643137931824, 0.0009830370545387268, -0.5158555507659912, -0.09136822074651718, 2.3273444175720215, -0.05640910938382149, -0.31618866324424744, -0.5662450194358826, -0.19284194707870483, -0.4643620252609253, -0.3865956664085388, -0.16815444827079773, -0.07853788882493973, -0.31072998046875, -0.19770094752311707, -0.1366054117679596, -0.17374393343925476, -0.2597183287143707, -0.12354724109172821, -0.2357589602470398, -0.23670010268688202, -0.013164588250219822, 0.7532580494880676, -0.2063852995634079, 0.226292684674263, -0.26092156767845154, 0.01570749282836914, -0.2585209012031555, 0.01913617178797722, 0.13356101512908936, 0.0020408318378031254, 4.068768501281738, -0.6521393656730652, -0.5995261073112488, -0.5401068925857544, -0.6384581923484802, -0.6184713840484619, 4.188827037811279, 0.979729413986206, -0.11496388167142868, 0.0489715114235878, -0.42047879099845886, -0.45739611983299255, -0.05320495739579201, -0.3027171194553375, 0.9859205484390259, -0.24097414314746857, -0.21453966200351715, -0.28484681248664856, -0.0633561760187149, -0.44195693731307983, -0.3990795612335205, -0.34514671564102173, -0.46846315264701843, -0.4003543257713318, -0.09648097306489944, 0.5331571698188782, 0.17446880042552948, -0.20297108590602875, 0.2882896661758423, -0.022919122129678726, 0.4179949164390564, 0.17644056677818298, 0.5372217297554016, -0.20273476839065552, -0.22610536217689514, -0.28407394886016846, -0.07149423658847809, -0.33608144521713257, -0.4488934874534607, -0.3175862431526184, -0.44326043128967285, -0.25087499618530273, -0.11870608478784561, 0.4016556143760681, 0.11762689799070358, 0.09313642233610153, 0.46961691975593567, -0.0857323408126831, 0.049146369099617004, 0.13327573239803314, 0.43011391162872314, 0.14633752405643463, 0.09349134564399719, 0.3407578468322754, 0.26907727122306824, 0.27804020047187805, 0.14020779728889465, 0.19084018468856812, 0.13411685824394226, 0.2047174870967865, 0.3131532371044159, 0.29422587156295776, 0.2145380824804306, -0.1565731316804886, -0.5503890514373779, 0.5113904476165771, -0.26440227031707764, -0.0019220340764150023, 0.05817968770861626, 0.14184430241584778, 0.05032648518681526, 0.034762244671583176, 1.0341176986694336, -0.521907389163971, -0.5150336027145386, -0.6158703565597534, -0.5466507077217102, -0.5514159798622131, 1.8106822967529297, 1.0957798957824707, 0.11043291538953781, 0.033906806260347366, -3.532021999359131, 0.3134150207042694, 0.3660540282726288, 0.06146513670682907, 0.9629597663879395, -0.2972184121608734, -0.16722950339317322, -0.15988515317440033, 0.2653404474258423, -0.4015982747077942, -0.14855362474918365, -0.06525570154190063, -0.17576533555984497, 0.010196874849498272, 0.2861711382865906, 1.6764960289001465, -0.2683328092098236, 0.9386184811592102, -0.12258940190076828, -0.2898487150669098, -0.3754420876502991, -0.2279609739780426, 1.183942437171936, 0.14561913907527924, 0.1549932211637497, 0.2643972933292389, -0.1415252685546875, 0.010055596008896828, 0.1990278661251068, 0.08420013636350632, 0.19208915531635284, 0.13995219767093658, -0.21709728240966797, 0.14242438971996307, 0.02348112314939499, -0.49386391043663025, 0.7142454981803894, -0.2089088261127472, 0.6764042377471924, -0.07206510752439499, 0.3860762119293213, -0.27888667583465576, -0.1774066537618637, -0.18043892085552216, -0.22681879997253418, -0.41470131278038025, -0.2957431972026825, -0.3810703456401825, -0.4094208776950836, -0.3242120146751404, -0.24741864204406738, 0.1994210183620453, 0.13289570808410645, 0.2571597397327423, 0.17822085320949554, 0.14238648116588593, -1.430978775024414, 0.15393178164958954, 0.0765819400548935, 0.041161682456731796, 0.04236948490142822, 0.06412448734045029, -2.0537893772125244, 0.7924742102622986, 0.8416904211044312, 0.8336144685745239, 0.7805094718933105, 0.8441013097763062, -2.220691442489624, -1.149783968925476, -0.017632437869906425, -0.48156246542930603, -0.5819774270057678, 1.9234470129013062, -0.5484808683395386, -0.04182607680559158, -0.8270586133003235, 0.009713927283883095, -0.010336777195334435, 0.4057943522930145, 0.2511042356491089, 0.07659764587879181, 0.007386196404695511, 0.12127449363470078, 0.11878688633441925, -0.015167576260864735, 0.3200792372226715, 0.930482804775238, 0.04852788895368576, -0.9249443411827087, 0.6415373086929321, -1.343508243560791, 0.7306382060050964, -0.06739093363285065, 0.38613396883010864, 0.17627446353435516, 0.2661932110786438, 0.19919875264167786, -0.15087471902370453, 0.38520175218582153, 0.34585896134376526, 0.40415918827056885, 0.40912124514579773, 0.4745814800262451, -0.25271207094192505, -0.5139438509941101, 0.6284428238868713, -0.9034333825111389, -0.03169219195842743, 1.3375766277313232, -0.7798509001731873, 0.8520838022232056, -0.5266452431678772, 0.15590515732765198, -0.1515761911869049, -0.058200903236866, -2.3356738090515137, 0.5143847465515137, 0.5050004720687866, 0.46278801560401917, 0.4497247636318207, 0.4548056721687317, -1.698102355003357, 0.8888143301010132, 0.22984206676483154, -0.20019125938415527, 0.522163450717926, 1.1862019300460815, -0.6544101238250732, 0.3543533384799957, -3.7933475971221924, 0.1095113754272461, 0.2639457881450653, 0.25980496406555176, 0.21437561511993408, 0.22808369994163513, 0.3069211542606354, 0.3238115906715393, 0.32978492975234985, 0.3073720335960388, 0.3057582974433899, -0.27209749817848206, -0.11627910286188126, -0.31835994124412537, 0.008762096986174583, -0.21173971891403198, 1.5770032405853271, -0.20205864310264587, 0.13639405369758606, -0.02954142726957798, 0.3679981827735901, 0.14276418089866638, 0.9331377744674683, -0.18121613562107086, -0.1055450588464737, 0.0025584266986697912, -0.05805951729416847, -0.12392310053110123, 0.5575374364852905, 0.5309606194496155, 0.5572630167007446, -1.0867011547088623, 0.7712098956108093, 0.8136457800865173, -2.6078312397003174, 0.1227140948176384, 0.5501635670661926, 0.0364191047847271, 0.17924639582633972, -0.036610037088394165, -0.39082610607147217, 0.42314013838768005, 0.45348528027534485, 0.4279184639453888, 0.34074652194976807, 0.3491078317165375, -0.09353934228420258, -0.3505789339542389, -0.14447659254074097, -1.2921220064163208, 1.568078875541687, -0.23684808611869812, -0.29966607689857483, -0.45149552822113037, -0.23390182852745056, -0.12317384034395218, -0.2847287058830261, -0.27634871006011963, -0.01870308257639408, -0.4379304349422455, -0.3708422780036926, -0.38068297505378723, -0.4102143347263336, -0.3585169315338135, 0.026470554992556572, 0.38620537519454956, 0.19713366031646729, -1.0224984884262085, 0.35527652502059937, 0.09764619916677475, 0.21229147911071777, 0.26517266035079956, 0.41194963455200195, 0.05754423886537552, -0.004757042042911053, 0.011047757230699062, 2.407395601272583, -0.6033074259757996, -0.7186604142189026, -0.6939387321472168, -0.6753502488136292, -0.7322435975074768, 1.6942166090011597, 1.2356334924697876, -0.05438186228275299, 0.07154428213834763, -2.046252727508545, 0.2044687420129776, 0.2214077115058899, 0.006423333194106817, 1.52995765209198, 0.17203804850578308, 0.266050785779953, 0.22329165041446686, 0.1932835876941681, 0.2748119533061981, 0.18607939779758453, 0.259673535823822, 0.27396807074546814, 0.2407439798116684, 0.22675487399101257, -0.11935688555240631, -0.2627714276313782, 0.014959791675209999, 2.441713809967041, -0.23648115992546082, -0.6433615684509277, -0.20862875878810883, -0.2235214114189148],
          "biases": [-0.5977774262428284, -0.4460602402687073, 1.0916638374328613, -0.8548799753189087, -0.697685182094574, -0.3940545320510864, -0.1669871211051941, -0.5110601782798767, 0.025169704109430313, -0.14803588390350342, 0.8346840143203735, 0.4991455078125, -0.6750736236572266, 0.7171172499656677, 0.6915029883384705, 0.7281476259231567, 0.7378267645835876, -0.8647087812423706, 0.5184292197227478, 0.3672131299972534, -0.5504847168922424, 0.7613704204559326, -0.6474329233169556, -0.4973651170730591, -0.6441470980644226, -0.48183733224868774, -0.7350220084190369, -0.3220103085041046, -0.10913505405187607, 0.8010539412498474, 0.6880775690078735, -0.7445423007011414]
        }, {
          "type": "tanh"
        }, {
          "type": "linear",
          "name": "layer2",
          "inSize": 32,
          "outSize": 18,
          "weights": [0.0077757081016898155, 0.41290223598480225, 0.5091837048530579, -0.6691581010818481, -0.4425209164619446, 0.1568055897951126, 0.4885304570198059, -1.9784091711044312, -0.02314664237201214, -0.17482171952724457, 1.9778683185577393, -0.6976326107978821, -2.0120294094085693, 0.3854154646396637, 0.13253207504749298, 1.869754433631897, 0.6177352666854858, -0.1218886598944664, 0.47469645738601685, -0.4584844410419464, -0.29231300950050354, 0.15843930840492249, 0.04706773906946182, 0.08885166049003601, -0.3572811782360077, 0.03512592241168022, -0.33083784580230713, -0.09066027402877808, -0.4790739119052887, 2.176447868347168, 0.3187835216522217, -3.6200382709503174, -0.6555016040802002, -1.1959234476089478, 0.42640480399131775, -0.5051906704902649, -0.44217151403427124, -0.14015039801597595, 0.4510630965232849, 0.32914504408836365, 0.0981883853673935, -0.09578962624073029, 1.105209469795227, 0.533274233341217, -0.4023791551589966, 0.1548519730567932, 0.06399930268526077, 2.605872869491577, 2.8994321823120117, -0.5867589712142944, -0.15923552215099335, 0.794746994972229, 0.2065710574388504, 0.4035893678665161, -0.43230903148651123, 0.6809802055358887, -3.497054100036621, -0.15992681682109833, -0.07323268055915833, -0.4355544447898865, -0.2761230170726776, 0.9681355357170105, -0.0902707502245903, 0.1703067570924759, 0.23005032539367676, -0.0763491839170456, 0.09700936824083328, -0.009292521513998508, -0.1202486902475357, -0.09341325610876083, 0.28808310627937317, -5.651943206787109, 0.003523322055116296, 0.8159664273262024, 0.6863759756088257, -0.38666191697120667, -3.5910208225250244, -0.5692465305328369, -0.023410821333527565, 1.3900210857391357, 0.599221408367157, 0.18020983040332794, 0.10385679453611374, -0.45766639709472656, 0.2171258181333542, 0.026431012898683548, 0.18434470891952515, 0.1517520248889923, 0.6020963788032532, 0.12000774592161179, 0.07224094867706299, 0.30330172181129456, 0.3030427098274231, 2.4059436321258545, -0.05452689900994301, -0.39498236775398254, -0.08846461027860641, 0.2542017102241516, 0.03022916428744793, -0.22481806576251984, 0.31223151087760925, -0.07263922691345215, -0.209829181432724, -0.12360233068466187, 0.23294977843761444, -0.012346836738288403, 0.31499671936035156, -1.2484304904937744, -0.17485633492469788, 0.0561315082013607, 1.3512375354766846, 0.12124691158533096, -0.2572363317012787, 0.3954731822013855, 2.4970710277557373, 0.11784464865922928, -0.823912501335144, 0.07501322031021118, -0.2528155446052551, 0.025459520518779755, 0.01528114266693592, -0.8390399217605591, -0.25364384055137634, 0.1589241474866867, -1.0437681674957275, 0.11334329098463058, 4.267564296722412, -1.5176677703857422, -0.30366063117980957, -0.19779251515865326, -3.405005931854248, 3.073178768157959, 2.1461992263793945, 0.30646854639053345, -0.3410024642944336, 0.18545052409172058, 0.06551404297351837, 0.31060463190078735, -1.4716620445251465, -1.026027798652649, 0.26643338799476624, -1.9287651777267456, 0.09928577393293381, -0.7194047570228577, -1.1104063987731934, 2.388373613357544, 0.18230952322483063, 0.18288791179656982, -0.030134165659546852, -0.8835839629173279, -0.06013357266783714, 0.44596657156944275, 0.06997716426849365, -0.2180938422679901, 0.49329328536987305, 0.4646751582622528, -0.4419441223144531, -0.8631224036216736, 0.04163531959056854, 0.36660853028297424, 0.22365151345729828, -0.18494945764541626, 3.0588390827178955, -2.122812032699585, -1.285120964050293, -0.4853101372718811, 0.1275700479745865, 0.03188086673617363, -0.55304354429245, -0.8213322758674622, 1.6235557794570923, 1.1866004467010498, 0.04165112227201462, 1.8097938299179077, -0.07986798882484436, 0.674014687538147, 0.8374638557434082, -1.5840036869049072, -0.1143321841955185, -0.1745692789554596, -0.684719979763031, 1.163670539855957, 0.021713774651288986, -1.2735517024993896, -0.373677134513855, 0.03317487984895706, -0.901481568813324, -0.4413917660713196, 0.2665691077709198, 0.13408081233501434, -0.006396416574716568, -0.21560116112232208, -0.4430425465106964, 0.3385028541088104, 0.16403163969516754, -0.1658831238746643, 0.15352800488471985, -0.09763438999652863, -0.5820591449737549, -0.1382187455892563, -0.021289285272359848, -0.14091412723064423, 0.4011363685131073, -1.5206748247146606, -0.0643221065402031, 0.004514745902270079, 1.3511213064193726, 0.2912725806236267, -0.16266722977161407, 0.2540317177772522, 3.0064287185668945, 0.2729046046733856, -0.7458640933036804, 0.15490639209747314, -0.44024595618247986, -0.058758653700351715, -0.07140227407217026, -1.0738537311553955, -0.2263851910829544, 0.04029252752661705, -1.2145787477493286, 0.16407528519630432, 4.18257999420166, -1.4155246019363403, 0.20637568831443787, -0.2138034999370575, 2.685589551925659, -1.4749770164489746, -1.1539570093154907, -0.24254779517650604, 0.23740434646606445, 0.02189452201128006, -0.3504503071308136, -0.9491624236106873, 0.607756495475769, 0.9229447841644287, 0.08896933495998383, 1.3748537302017212, -0.11856228858232498, 0.11826714873313904, 0.3603872060775757, -1.6265851259231567, -0.08074526488780975, -0.9760944247245789, 0.25696873664855957, 0.3052803874015808, 0.09261681139469147, -1.412892460823059, -0.3644803464412689, 0.12741594016551971, -0.19002768397331238, -1.021418809890747, 0.14907877147197723, 0.1441362500190735, -0.15245167911052704, -0.24495525658130646, 1.283569574356079, 0.21598321199417114, 0.7078304886817932, -0.21338960528373718, -0.09333277493715286, 0.04456678777933121, 0.1310901641845703, 0.16357189416885376, -0.36612382531166077, -0.8151832818984985, -0.5372657775878906, 0.22453254461288452, 0.43072494864463806, 0.8383143544197083, -0.14161652326583862, -0.9761422872543335, -0.9279972314834595, -0.43522554636001587, -0.24967050552368164, -1.7348333597183228, -0.01617645099759102, -0.23379094898700714, 0.6863012909889221, -1.203722357749939, 0.40008991956710815, 0.27950870990753174, 0.07849755883216858, -0.8435077667236328, -0.059934522956609726, -0.5558035969734192, -0.2600218951702118, -0.21469905972480774, -0.1668502241373062, -1.4963449239730835, 0.4176994264125824, -0.3152848184108734, -0.34224894642829895, -1.996541142463684, -0.44548332691192627, -0.9314178228378296, 0.9905760288238525, 0.3350280523300171, 2.192401170730591, 0.8074355125427246, -0.4376284182071686, 0.666869044303894, 0.10920753329992294, 1.49068284034729, 2.5541625022888184, -0.5314637422561646, -0.012577826157212257, -0.04477249085903168, -0.7245154976844788, 2.930826425552368, -0.07756654173135757, -0.5189763307571411, 0.13422268629074097, 0.0319536067545414, -2.183790683746338, 0.3162555396556854, -0.055783700197935104, 1.6709904670715332, 0.05237714573740959, -0.28896352648735046, 0.022168759256601334, 0.44787824153900146, 0.43171393871307373, -1.204357385635376, -0.2632444202899933, -0.27760693430900574, 0.7137661576271057, 0.6881952881813049, 0.0336943194270134, -0.43150418996810913, 1.4418545961380005, -1.135701298713684, -0.19964154064655304, 0.44944125413894653, -0.024205707013607025, 1.0705950260162354, 1.0484750270843506, 0.14195162057876587, 0.356719970703125, 0.7586819529533386, -1.0477160215377808, 1.1163406372070312, 0.05212559923529625, -0.1627827286720276, -1.7824697494506836, 0.019697707146406174, -0.9521794319152832, -0.3006175756454468, -0.7582169771194458, -0.3959759473800659, 0.18025195598602295, -4.4616169929504395, 1.3574540615081787, 0.14877532422542572, -0.1796068549156189, -0.07048160582780838, 0.061041079461574554, 0.41895899176597595, 0.11238225549459457, 0.3633964955806732, -0.27247658371925354, -0.3341500759124756, -0.9363242387771606, 0.3280872404575348, 0.4583832025527954, 0.0005831052549183369, -0.7684146761894226, -1.1168127059936523, -1.0733948945999146, 0.04693452641367912, -0.41456273198127747, -0.897502064704895, 0.6012725830078125, -0.49486345052719116, 1.112583041191101, -0.18505136668682098, 0.33485937118530273, 0.6855741143226624, 0.27886703610420227, -0.5466240048408508, 0.24292205274105072, -0.7895633578300476, -0.5911941528320312, 0.1549910604953766, 0.3127083480358124, -0.8187338709831238, 0.095339834690094, 0.188858762383461, 0.7981730103492737, -3.700117826461792, -0.4294208884239197, -0.10401683300733566, 1.9235899448394775, 0.35516372323036194, 1.6346176862716675, 0.15441326797008514, 0.2184717059135437, 0.31755077838897705, 0.0036847617011517286, -0.0254973117262125, 0.6948157548904419, 0.1911076158285141, 0.002363713923841715, 0.12329862266778946, -1.2074710130691528, 4.085611820220947, 0.13269081711769104, -0.20143423974514008, 0.047312669456005096, 0.23203277587890625, -3.556364059448242, 0.3199596703052521, -0.04063066467642784, 0.4272023141384125, -0.033173684030771255, -0.31113433837890625, 0.0957769826054573, -0.3455151915550232, -0.06081908196210861, 0.5848840475082397, 1.5064393281936646, -2.1665613651275635, -1.382842779159546, 0.0054140230640769005, 2.3453457355499268, 0.5900619029998779, 0.7138792872428894, 0.131704643368721, 0.21108990907669067, 0.025306126102805138, 0.6393096446990967, -0.5436078310012817, 0.42598798871040344, 0.2764247953891754, 0.40133538842201233, 1.0039165019989014, -0.793233335018158, 2.3673758506774902, -0.20795601606369019, -0.005314219277352095, 0.5818814039230347, -0.22926338016986847, -1.5456520318984985, 1.2346196174621582, -0.31764352321624756, -0.01635449007153511, 0.588860809803009, 0.23024655878543854, 0.9587855339050293, 0.3259178698062897, -0.1706465780735016, 0.1822616010904312, 0.020647788420319557, 0.34176331758499146, 0.13272754848003387, 0.18034012615680695, -0.3380751609802246, -0.2460414320230484, -1.1279970407485962, 0.1912655383348465, 0.49066683650016785, 0.11193058639764786, -0.8438247442245483, -1.2418098449707031, -1.1986675262451172, 0.14983591437339783, -0.5754566192626953, -0.781794011592865, 0.6081408262252808, -0.26070165634155273, 1.516127347946167, -0.3788047730922699, 0.3148093521595001, 0.685230016708374, 0.37411490082740784, -0.42568114399909973, 0.47370120882987976, -0.755039393901825, -0.8286342024803162, 0.12833130359649658, -3.3795323371887207, -0.7774329781532288, 0.07400263100862503, 0.5111241340637207, -0.023350751027464867, -0.05747207626700401, -0.5985429286956787, 0.031535785645246506, 0.0020057919900864363, 0.0622507706284523, -0.08608647435903549, 0.08776397258043289, 0.24511165916919708, -0.4483794867992401, 1.337977647781372, 0.5135476589202881, 0.6090275049209595, -0.13138483464717865, 0.11955131590366364, 0.2826325595378876, 0.08661040663719177, 0.08583011478185654, -4.1574177742004395, 0.7793861627578735, -0.5619121193885803, -1.6615506410598755, -0.033306147903203964, 0.004332832992076874, -0.3193873465061188, 0.36991187930107117, 0.07710568606853485, -0.009500022977590561, 0.0985729917883873, 0.06401675939559937, 3.3283629417419434, -2.475886821746826, -1.4479701519012451, -0.3741016089916229, 0.22584828734397888, -0.523277997970581, -0.1110844761133194, -0.43428531289100647, 1.435368537902832, 0.6570509076118469, -0.4651154577732086, 1.4100115299224854, -0.004735045600682497, 0.7224093079566956, 0.8269947171211243, -1.811521291732788, -0.17779825627803802, -0.4058065414428711, -0.32725411653518677, 0.393252432346344, 0.15516287088394165, -0.6674215793609619, -0.11046592891216278, 0.0435674823820591, -0.25437524914741516, -0.3275063931941986, 0.5545727610588074, 0.7628373503684998, -0.03084138035774231, -0.8923348784446716, 0.039155639708042145, -0.3553025722503662, 0.18809936940670013, 0.13690905272960663, -0.48034048080444336, 0.042032625526189804, 0.26010870933532715, -5.38661003112793, -0.009289280511438847, 0.6958577036857605, 0.4899147152900696, -0.28747180104255676, -3.117020606994629, -0.6445060968399048, 0.10737650096416473, 1.721633791923523, 1.1860551834106445, -0.09055572748184204, -0.07514411211013794, -0.5105567574501038, 0.32434558868408203, 0.1695086658000946, 0.0168368611484766, 0.4789654016494751, 0.09417984634637833, 0.01406265702098608, 0.015472154133021832, 0.12726561725139618, 0.4190627336502075, 2.3918304443359375, 0.008510303683578968, -0.1302485316991806],
          "biases": [-0.10941487550735474, -0.47979477047920227, 0.042191505432128906, 0.8632391095161438, -0.8207206726074219, 0.9874414801597595, 0.861794114112854, 0.8513725399971008, 0.1698157787322998, 0.15859796106815338, -0.3674246072769165, -0.4861888289451599, 0.04136831685900688, 0.7536246180534363, -0.47192102670669556, 0.6234723925590515, 1.272043228149414, -0.00984013918787241]
        }, {
          "type": "relu"
        }, {
          "type": "linear",
          "name": "layer3",
          "inSize": 18,
          "outSize": 2,
          "weights": [-2.165719985961914, -2.092787265777588, -2.6395230293273926, 0.07762095332145691, 0.8804767727851868, -3.5592191219329834, 0.06125612556934357, -3.753222942352295, -2.4799535274505615, -2.3545265197753906, -2.4274086952209473, -2.5718860626220703, -2.1872692108154297, 0.033375635743141174, -2.44765043258667, 0.05112552270293236, -3.7818195819854736, -2.7396814823150635, -1.8428759574890137, -1.4867494106292725, -2.6303155422210693, -3.913726806640625, -3.6188406944274902, -0.008140563033521175, -3.6424100399017334, 0.05646122619509697, 0.26767632365226746, -1.4970022439956665, -1.7445920705795288, 0.3971047103404999, -2.6470038890838623, -4.109577655792236, 0.4165289103984833, -3.7363228797912598, 0.05702132359147072, -2.267982006072998],
          "biases": [3.8272976875305176, 1.882034182548523]
        }, {
          "type": "sigmoid"
        }]
      };
    }, {}], 81: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Model_1 = require("./Model"),
          Feature_1 = require("../Feature"),
          config = require("./HomeWorkModel.json");
      var HomeWorkModel = function (_Model_1$Model) {
        _inherits(HomeWorkModel, _Model_1$Model);

        function HomeWorkModel() {
          _classCallCheck(this, HomeWorkModel);

          return _possibleConstructorReturn(this, (HomeWorkModel.__proto__ || Object.getPrototypeOf(HomeWorkModel)).call(this, config));
        }

        _createClass(HomeWorkModel, [{
          key: "generators",
          value: function generators(e, r, o) {
            return new Map([["is", function () {
              if (r) return new Map([["home", new Feature_1.Feature(Feature_1.Feature.Type.string, o[0], r)], ["work", new Feature_1.Feature(Feature_1.Feature.Type.string, o[1], r)]]);
            }]]);
          }
        }]);

        return HomeWorkModel;
      }(Model_1.Model);

      exports.HomeWorkModel = HomeWorkModel;
    }, { "../Feature": 77, "./HomeWorkModel.json": 80, "./Model": 83 }], 82: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var HomeWorkModel_1 = require("../HomeWorkModel");
      var ModelManager = function () {
        function ModelManager() {
          _classCallCheck(this, ModelManager);

          this.models = [], this.models.push(new HomeWorkModel_1.HomeWorkModel());
        }

        _createClass(ModelManager, [{
          key: "update",
          value: function update(e, o) {
            var _iteratorNormalCompletion53 = true;
            var _didIteratorError53 = false;
            var _iteratorError53 = undefined;

            try {
              for (var _iterator53 = this.models[Symbol.iterator](), _step53; !(_iteratorNormalCompletion53 = (_step53 = _iterator53.next()).done); _iteratorNormalCompletion53 = true) {
                var t = _step53.value;
                var s = [];var _iteratorNormalCompletion54 = true;
                var _didIteratorError54 = false;
                var _iteratorError54 = undefined;

                try {
                  for (var _iterator54 = t.config.features[Symbol.iterator](), _step54; !(_iteratorNormalCompletion54 = (_step54 = _iterator54.next()).done); _iteratorNormalCompletion54 = true) {
                    var _o2 = _step54.value;
                    var _t27 = e.get(_o2);if (_t27) {
                      var _e25 = _t27.getVector();_e25 && s.push(_e25);
                    }
                  }
                } catch (err) {
                  _didIteratorError54 = true;
                  _iteratorError54 = err;
                } finally {
                  try {
                    if (!_iteratorNormalCompletion54 && _iterator54.return) {
                      _iterator54.return();
                    }
                  } finally {
                    if (_didIteratorError54) {
                      throw _iteratorError54;
                    }
                  }
                }

                if (s.length === t.config.features.length) {
                  var _e24 = [].concat.apply([], s);t.execute(_e24, o);
                }
              }
            } catch (err) {
              _didIteratorError53 = true;
              _iteratorError53 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion53 && _iterator53.return) {
                  _iterator53.return();
                }
              } finally {
                if (_didIteratorError53) {
                  throw _iteratorError53;
                }
              }
            }
          }
        }]);

        return ModelManager;
      }();

      exports.ModelManager = ModelManager;
    }, { "../HomeWorkModel": 81 }], 83: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var Feature_1 = require("../Feature"),
          mixins_1 = require("../mixins"),
          nn = require("adnn/nn"),
          Tensor = require("adnn/tensor");
      var Model = function () {
        function Model(e) {
          _classCallCheck(this, Model);

          this.config = e, this.network = nn.deserializeJSON(e);
        }

        _createClass(Model, [{
          key: "generate",
          value: function generate(e, r, n) {
            this.publish(e, this.generators(e, r, n));
          }
        }, {
          key: "generators",
          value: function generators(e, r, n) {
            return new Map();
          }
        }, {
          key: "execute",
          value: function execute(e, r) {
            if (!this.config.networks[0] || !this.config.networks[0].inSize) return;var n = this.config.networks[0].inSize;if (e.length !== n) return;var t = new Tensor([n]).fromFlatArray(e),
                i = this.network.eval(t);this.generate("models", r, i.data);
          }
        }]);

        return Model;
      }();

      exports.Model = Model, mixins_1.applyMixins(Model, [Feature_1.Feature.Publisher]);
    }, { "../Feature": 77, "../mixins": 94, "adnn/nn": 8, "adnn/tensor": 18 }], 84: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var textile_crochet_1 = require("textile-crochet"),
          HistogramManager_1 = require("./Managers/HistogramManager"),
          Feature_1 = require("../Feature"),
          mixins_1 = require("../mixins"),
          luxon_1 = require("luxon");
      var CircularHistogram = function (_textile_crochet_1$Ci) {
        _inherits(CircularHistogram, _textile_crochet_1$Ci);

        function CircularHistogram(e, t) {
          var r = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : [];

          _classCallCheck(this, CircularHistogram);

          return _possibleConstructorReturn(this, (CircularHistogram.__proto__ || Object.getPrototypeOf(CircularHistogram)).call(this, e, t, r));
        }

        _createClass(CircularHistogram, [{
          key: "generate",
          value: function generate(e, t, r) {
            this.publish(e, this.generators(e, t, r));
          }
        }, {
          key: "generators",
          value: function generators(e, t, r) {
            var _this31 = this;

            return new Map([["count", function () {
              var e = _this31.itemCount,
                  t = _this31.nearestBin(r),
                  a = t ? t.count / e : 0;return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, e)], ["proportional", new Feature_1.Feature(Feature_1.Feature.Type.double, a)], ["new", new Feature_1.Feature(Feature_1.Feature.Type.boolean, e < 2)], ["familiar", new Feature_1.Feature(Feature_1.Feature.Type.boolean, e >= 2 && e <= 10)], ["known", new Feature_1.Feature(Feature_1.Feature.Type.boolean, e > 10)]]);
            }], ["mean", function () {
              var e = _this31.mean();if (void 0 === e) return;var t = -_this31.shortestDistance(r, e),
                  a = t / _this31.modulo;return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, e)], ["distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, t)], ["scaled_distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, a)], ["earlier_than", new Feature_1.Feature(Feature_1.Feature.Type.boolean, a > 0)], ["later_than", new Feature_1.Feature(Feature_1.Feature.Type.boolean, a < 0)]]);
            }], ["mode", function () {
              var e = _this31.largestBin();if (void 0 === e) return;var t = e.center,
                  a = -_this31.shortestDistance(r, t),
                  u = a / _this31.modulo;return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, t)], ["distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, a)], ["scaled_distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, u)], ["is_earlier", new Feature_1.Feature(Feature_1.Feature.Type.boolean, u > 0)], ["is_later", new Feature_1.Feature(Feature_1.Feature.Type.boolean, u < 0)]]);
            }], ["nearest", function () {
              var e = _this31.nearestBin(r);if (void 0 !== e) return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, e.center)], ["count", new Feature_1.Feature(Feature_1.Feature.Type.int, e.count)], ["proportion", new Feature_1.Feature(Feature_1.Feature.Type.double, e.count / _this31.itemCount)]]);
            }], ["consistency", function () {
              var e = _this31.resultantLength();if (void 0 !== e) return new Map([["score", new Feature_1.Feature(Feature_1.Feature.Type.double, e)], ["is_singular", new Feature_1.Feature(Feature_1.Feature.Type.boolean, e > 1 - 1e-6)], ["is_consistent", new Feature_1.Feature(Feature_1.Feature.Type.boolean, e >= .8)], ["is_variable", new Feature_1.Feature(Feature_1.Feature.Type.boolean, e < .8)]]);
            }], ["normality", function () {
              var e = _this31.largestBin();if (void 0 === e) return;var t = _this31.shortestDistance(r, e.center),
                  a = _this31.density(r) * (t < 0 ? -1 : 1);return new Map([["score", new Feature_1.Feature(Feature_1.Feature.Type.double, a)], ["is_earlier", new Feature_1.Feature(Feature_1.Feature.Type.boolean, t < 0 && a < .2)], ["is_later", new Feature_1.Feature(Feature_1.Feature.Type.boolean, t > 0 && a < .2)]]);
            }], ["seven_windows", function () {
              var e = _this31.modulo / 7,
                  t = [].concat(_toConsumableArray(Array(7))).map(function (t, r) {
                return r * e + e;
              });var a = void 0,
                  u = 0;var n = [];var _iteratorNormalCompletion55 = true;
              var _didIteratorError55 = false;
              var _iteratorError55 = undefined;

              try {
                for (var _iterator55 = t[Symbol.iterator](), _step55; !(_iteratorNormalCompletion55 = (_step55 = _iterator55.next()).done); _iteratorNormalCompletion55 = true) {
                  var _e26 = _step55.value;
                  var _t28 = _this31.countItems(u, _e26) / _this31.itemCount;r > u && r <= _e26 && (a = _t28), n.push(_t28), u = _e26;
                }
              } catch (err) {
                _didIteratorError55 = true;
                _iteratorError55 = err;
              } finally {
                try {
                  if (!_iteratorNormalCompletion55 && _iterator55.return) {
                    _iterator55.return();
                  }
                } finally {
                  if (_didIteratorError55) {
                    throw _iteratorError55;
                  }
                }
              }

              if (void 0 !== a) return new Map([["current", new Feature_1.Feature(Feature_1.Feature.Type.double, a)], ["proportions", new Feature_1.Feature(Feature_1.Feature.Type.double, n)]]);
            }], ["eight_windows", function () {
              var e = _this31.modulo / 8,
                  t = [].concat(_toConsumableArray(Array(8))).map(function (t, r) {
                return r * e + e;
              });var a = void 0,
                  u = 0;var n = [];var _iteratorNormalCompletion56 = true;
              var _didIteratorError56 = false;
              var _iteratorError56 = undefined;

              try {
                for (var _iterator56 = t[Symbol.iterator](), _step56; !(_iteratorNormalCompletion56 = (_step56 = _iterator56.next()).done); _iteratorNormalCompletion56 = true) {
                  var _e27 = _step56.value;
                  var _t29 = _this31.countItems(u, _e27) / _this31.itemCount;r > u && r <= _e27 && (a = _t29), n.push(_t29), u = _e27;
                }
              } catch (err) {
                _didIteratorError56 = true;
                _iteratorError56 = err;
              } finally {
                try {
                  if (!_iteratorNormalCompletion56 && _iterator56.return) {
                    _iterator56.return();
                  }
                } finally {
                  if (_didIteratorError56) {
                    throw _iteratorError56;
                  }
                }
              }

              if (void 0 !== a) return new Map([["current", new Feature_1.Feature(Feature_1.Feature.Type.double, a)], ["proportions", new Feature_1.Feature(Feature_1.Feature.Type.double, n)]]);
            }]]);
          }
        }]);

        return CircularHistogram;
      }(textile_crochet_1.CircularHistogram);

      exports.CircularHistogram = CircularHistogram, mixins_1.applyMixins(CircularHistogram, [HistogramManager_1.HistogramMixins, Feature_1.Feature.Publisher]), function (e) {
        e.Config = function () {
          function _class4(e, t, r, a) {
            _classCallCheck(this, _class4);

            this.maxBins = e, this.modulo = t, this.addOrCreateOn = r, this.generateOn = a;
          }

          _createClass(_class4, [{
            key: "create",
            value: function create() {
              return new e(this.maxBins, this.modulo);
            }
          }, {
            key: "getValue",
            value: function getValue(e) {
              if (!e.timestamp) return;var t = luxon_1.DateTime.fromISO(e.timestamp);var r = void 0,
                  a = void 0;switch (this.modulo) {case textile_crochet_1.CircularHistogram.Unit.secondsOfDay:
                  r = "day", a = "seconds";break;case textile_crochet_1.CircularHistogram.Unit.daysOfWeek:
                  r = "week", a = "days";}return r && a ? { value: t.diff(t.startOf(r)).as(a), metadata: new Map([["offset", t.offset]]) } : void 0;
            }
          }]);

          return _class4;
        }();
      }(CircularHistogram = exports.CircularHistogram || (exports.CircularHistogram = {}));
    }, { "../Feature": 77, "../mixins": 94, "./Managers/HistogramManager": 88, "luxon": 22, "textile-crochet": 25 }], 85: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var textile_crochet_1 = require("textile-crochet"),
          HistogramManager_1 = require("./Managers/HistogramManager"),
          Feature_1 = require("../Feature"),
          mixins_1 = require("../mixins"),
          luxon_1 = require("luxon");
      var LinearHistogram = function (_textile_crochet_1$Li) {
        _inherits(LinearHistogram, _textile_crochet_1$Li);

        function LinearHistogram(e) {
          var t = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : [];

          _classCallCheck(this, LinearHistogram);

          return _possibleConstructorReturn(this, (LinearHistogram.__proto__ || Object.getPrototypeOf(LinearHistogram)).call(this, e, t));
        }

        _createClass(LinearHistogram, [{
          key: "generate",
          value: function generate(e, t, r) {
            this.publish(e, this.generators(e, t, r));
          }
        }, {
          key: "generators",
          value: function generators(e, t, r) {
            var _this33 = this;

            return new Map([["count", function () {
              var e = _this33.itemCount;if (e < 1) return;var t = _this33.nearestBin(r),
                  a = t ? t.count / e : 0;return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, e)], ["proportional", new Feature_1.Feature(Feature_1.Feature.Type.double, a)]]);
            }], ["mean", function () {
              var e = _this33.mean();if (void 0 === e) return;var t = e - r,
                  a = _this33.max(),
                  u = _this33.min();if (void 0 === a || void 0 === u) return;var n = t / (a - u),
                  i = Math.abs(e - 86400) < Math.abs(e - 604800),
                  s = Math.abs(e - 604800) < Math.abs(e - 2592e3);return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, e)], ["distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, t)], ["scaled_distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, n)], ["less_than", new Feature_1.Feature(Feature_1.Feature.Type.int, n > 0 ? 1 : 0)], ["more_than", new Feature_1.Feature(Feature_1.Feature.Type.int, n < 0 ? 1 : 0)], ["is_daily_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, i ? 1 : 0)], ["is_weekly_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, s ? 1 : 0)], ["is_monthly_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, !1 === i && !1 === s ? 1 : 0)]]);
            }], ["mode", function () {
              var e = _this33.largestBin();if (void 0 === e) return;var t = e.center,
                  a = t - r,
                  u = _this33.max(),
                  n = _this33.min();if (void 0 === u || void 0 === n) return;var i = a / (u - n),
                  s = Math.abs(t - 86400) < Math.abs(t - 604800),
                  F = Math.abs(t - 604800) < Math.abs(t - 2592e3);return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, t)], ["distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, a)], ["scaled_distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, i)], ["less_than", new Feature_1.Feature(Feature_1.Feature.Type.int, i > 0 ? 1 : 0)], ["more_than", new Feature_1.Feature(Feature_1.Feature.Type.int, i < 0 ? 1 : 0)], ["is_daily_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, s ? 1 : 0)], ["is_weekly_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, F ? 1 : 0)], ["is_monthly_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, !1 === s && !1 === F ? 1 : 0)]]);
            }], ["nearest", function () {
              var e = _this33.nearestBin(r);if (void 0 !== e) return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, e.center)], ["count", new Feature_1.Feature(Feature_1.Feature.Type.int, e.count)], ["proportion", new Feature_1.Feature(Feature_1.Feature.Type.double, e.count / _this33.itemCount)]]);
            }], ["normality", function () {
              var e = _this33.largestBin();if (void 0 === e) return;var t = e.center - r,
                  a = _this33.density(r) * (t < 0 ? -1 : 1);return new Map([["score", new Feature_1.Feature(Feature_1.Feature.Type.double, a)], ["is_shorter", new Feature_1.Feature(Feature_1.Feature.Type.int, t > 0 && a < .2 ? 1 : 0)], ["is_longer", new Feature_1.Feature(Feature_1.Feature.Type.int, t < 0 && a < .2 ? 1 : 0)]]);
            }]]);
          }
        }]);

        return LinearHistogram;
      }(textile_crochet_1.LinearHistogram);

      exports.LinearHistogram = LinearHistogram, mixins_1.applyMixins(LinearHistogram, [HistogramManager_1.HistogramMixins, Feature_1.Feature.Publisher]), function (e) {
        var t = function () {
          function t(e, _t30, r) {
            _classCallCheck(this, t);

            this.maxBins = e, this.addOrCreateOn = _t30, this.generateOn = r;
          }

          _createClass(t, [{
            key: "create",
            value: function create() {
              return new e(this.maxBins);
            }
          }, {
            key: "getValue",
            value: function getValue(e) {
              if (void 0 !== e.duration) return { value: e.duration / 1e3, metadata: new Map() };
            }
          }]);

          return t;
        }();

        e.Config = t;e.FrequencyConfig = function (_t31) {
          _inherits(_class5, _t31);

          function _class5() {
            _classCallCheck(this, _class5);

            return _possibleConstructorReturn(this, (_class5.__proto__ || Object.getPrototypeOf(_class5)).apply(this, arguments));
          }

          _createClass(_class5, [{
            key: "getValue",
            value: function getValue(e, t) {
              if (void 0 !== e.timestamp && t) return { value: luxon_1.DateTime.fromISO(e.timestamp).diff(luxon_1.DateTime.fromISO(t)).as("seconds"), metadata: new Map() };
            }
          }]);

          return _class5;
        }(t);
      }(LinearHistogram = exports.LinearHistogram || (exports.LinearHistogram = {}));
    }, { "../Feature": 77, "../mixins": 94, "./Managers/HistogramManager": 88, "luxon": 22, "textile-crochet": 25 }], 86: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var HistogramManager_1 = require("./HistogramManager"),
          textile_crochet_1 = require("textile-crochet"),
          CircularHistogram_1 = require("../CircularHistogram");var Config = CircularHistogram_1.CircularHistogram.Config;
      var CircularHistograms = function (_HistogramManager_1$H) {
        _inherits(CircularHistograms, _HistogramManager_1$H);

        _createClass(CircularHistograms, null, [{
          key: "fromJSON",
          value: function fromJSON(e) {
            if (!e || 0 === Object.keys(e).length) return new CircularHistograms(new Map());var r = new Map();var _iteratorNormalCompletion57 = true;
            var _didIteratorError57 = false;
            var _iteratorError57 = undefined;

            try {
              for (var _iterator57 = Object.keys(e)[Symbol.iterator](), _step57; !(_iteratorNormalCompletion57 = (_step57 = _iterator57.next()).done); _iteratorNormalCompletion57 = true) {
                var t = _step57.value;
                var a = e[t],
                    i = new Map();var _iteratorNormalCompletion58 = true;
                var _didIteratorError58 = false;
                var _iteratorError58 = undefined;

                try {
                  for (var _iterator58 = Object.keys(a)[Symbol.iterator](), _step58; !(_iteratorNormalCompletion58 = (_step58 = _iterator58.next()).done); _iteratorNormalCompletion58 = true) {
                    var _e28 = _step58.value;
                    var _r4 = a[_e28],
                        _t32 = _r4.instance;if (void 0 !== _t32) {
                      var _a9 = _t32.bins.data.map(function (e) {
                        var r = new CircularHistogram_1.CircularHistogram.Bin(e.center, e.count);return r.sum = e.sum, r;
                      }),
                          s = new CircularHistogram_1.CircularHistogram(_t32.maxBins, _t32.modulo, _a9);s.isWeighted = _t32.isWeighted, s.isAdaptive = _t32.isAdaptive, s.itemCount = _t32.itemCount, s.limits = _t32.limits, s.updated = _t32.updated;var o = _r4.metadata,
                          c = new Map();var _iteratorNormalCompletion59 = true;
                      var _didIteratorError59 = false;
                      var _iteratorError59 = undefined;

                      try {
                        for (var _iterator59 = Object.keys(o)[Symbol.iterator](), _step59; !(_iteratorNormalCompletion59 = (_step59 = _iterator59.next()).done); _iteratorNormalCompletion59 = true) {
                          var _e29 = _step59.value;
                          c.set(_e29, o[_e29]);
                        }
                      } catch (err) {
                        _didIteratorError59 = true;
                        _iteratorError59 = err;
                      } finally {
                        try {
                          if (!_iteratorNormalCompletion59 && _iterator59.return) {
                            _iterator59.return();
                          }
                        } finally {
                          if (_didIteratorError59) {
                            throw _iteratorError59;
                          }
                        }
                      }

                      var n = { instance: s, metadata: c };i.set(_e28, n);
                    }
                  }
                } catch (err) {
                  _didIteratorError58 = true;
                  _iteratorError58 = err;
                } finally {
                  try {
                    if (!_iteratorNormalCompletion58 && _iterator58.return) {
                      _iterator58.return();
                    }
                  } finally {
                    if (_didIteratorError58) {
                      throw _iteratorError58;
                    }
                  }
                }

                i.size > 0 && r.set(t, i);
              }
            } catch (err) {
              _didIteratorError57 = true;
              _iteratorError57 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion57 && _iterator57.return) {
                  _iterator57.return();
                }
              } finally {
                if (_didIteratorError57) {
                  throw _iteratorError57;
                }
              }
            }

            return new CircularHistograms(r);
          }
        }]);

        function CircularHistograms(e) {
          _classCallCheck(this, CircularHistograms);

          var r = new Map([["arrivals_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.placesStart, [HistogramManager_1.Topic.placesTouch])], ["arrivals_dow", new Config(100, textile_crochet_1.CircularHistogram.Unit.daysOfWeek, HistogramManager_1.Topic.placesStart, [HistogramManager_1.Topic.placesTouch])], ["dwelling_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.placesTouch, [])], ["dwelling_dow", new Config(100, textile_crochet_1.CircularHistogram.Unit.daysOfWeek, HistogramManager_1.Topic.placesTouch, [])], ["departures_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.placesEnd, [HistogramManager_1.Topic.tripsTouch])], ["departures_dow", new Config(100, textile_crochet_1.CircularHistogram.Unit.daysOfWeek, HistogramManager_1.Topic.placesEnd, [HistogramManager_1.Topic.tripsTouch])], ["event_arrivals_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.eventsStart, [])], ["event_arrivals_dow", new Config(100, textile_crochet_1.CircularHistogram.Unit.daysOfWeek, HistogramManager_1.Topic.eventsStart, [])], ["states_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.statesTouch, [])]]);return _possibleConstructorReturn(this, (CircularHistograms.__proto__ || Object.getPrototypeOf(CircularHistograms)).call(this, e, r));
        }

        _createClass(CircularHistograms, [{
          key: "generators",
          value: function generators(e, r, t) {
            return new Map();
          }
        }]);

        return CircularHistograms;
      }(HistogramManager_1.HistogramManager);

      exports.CircularHistograms = CircularHistograms;
    }, { "../CircularHistogram": 84, "./HistogramManager": 88, "textile-crochet": 25 }], 87: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          rug = require("textile-rug"),
          textile_cycles_1 = require("textile-cycles"),
          Feature_1 = require("../../Feature"),
          mixins_1 = require("../../mixins"),
          HistogramManager_1 = require("./HistogramManager");
      var CyclesManager = function (_textile_cycles_1$Cyc) {
        _inherits(CyclesManager, _textile_cycles_1$Cyc);

        _createClass(CyclesManager, null, [{
          key: "fromJSON",
          value: function fromJSON(e) {
            if (!e || !e.cycles) return new CyclesManager([], e.working);try {
              return new CyclesManager(e.cycles, e.working);
            } catch (e) {
              return rug.log(e.toString(), "Error parsing CyclesManager"), new CyclesManager([]);
            }
          }
        }]);

        function CyclesManager(e, r) {
          var _this36;

          _classCallCheck(this, CyclesManager);

          (_this36 = _possibleConstructorReturn(this, (CyclesManager.__proto__ || Object.getPrototypeOf(CyclesManager)).call(this, e, r)), _this36), pubsub.subscribe(HistogramManager_1.Topic.placesMerge, function (e, r) {
            _this36.merge(r.updated, r.removed);
          }), pubsub.subscribe(HistogramManager_1.Topic.placesRemove, function (e, r) {
            _this36.remove(r);
          }), pubsub.subscribe(HistogramManager_1.Topic.tripsSummary, function (e, r) {
            var t = r;_this36.add(t.from, t.to, t.start, t.end), _this36.generate("cycles", t.to, 0);
          }), pubsub.subscribe(HistogramManager_1.Topic.placesTouch, function (e, r) {
            _this36.generate("cycles", r.association, r.duration);
          }), pubsub.subscribe(HistogramManager_1.Topic.tripsTouch, function (e, r) {
            _this36.generate("cycles", r.association, -1);
          }), pubsub.subscribe("features.models.is.home", function (e, r) {
            r.type === Feature_1.Feature.Type.double && r.value > .95 && r.association && _this36.setInitialAssociation(r.association);
          });return _this36;
        }

        _createClass(CyclesManager, [{
          key: "generate",
          value: function generate(e, r, t) {
            this.publish(e, this.generators(e, r, t));
          }
        }, {
          key: "add",
          value: function add(e, r, t, s) {
            _get(CyclesManager.prototype.__proto__ || Object.getPrototypeOf(CyclesManager.prototype), "add", this).call(this, e, r, t, s);
          }
        }, {
          key: "generators",
          value: function generators(e, r, t) {
            var _this37 = this;

            return new Map([["stops_left", function () {
              var e = [].concat.apply([], _get(CyclesManager.prototype.__proto__ || Object.getPrototypeOf(CyclesManager.prototype), "getCurrentCycles", _this37).call(_this37).map(function (e) {
                return e.stopsLeft(r);
              })).filter(function (e) {
                return void 0 !== e;
              });if (0 === e.length) return;var t = e.length > 0 ? e.reduce(function (e, r) {
                return e + r;
              }) : 0,
                  s = Math.round(t / e.length);return new Map([["mean", new Feature_1.Feature(Feature_1.Feature.Type.double, s)]]);
            }], ["time_left", function () {
              var e = [].concat.apply([], _get(CyclesManager.prototype.__proto__ || Object.getPrototypeOf(CyclesManager.prototype), "getCurrentCycles", _this37).call(_this37).map(function (e) {
                return e.timeAfter(r);
              })).filter(function (e) {
                return void 0 !== e;
              });if (0 === e.length) return;var s = (e.length > 0 ? e.reduce(function (e, r) {
                return e + r;
              }) : 0) / e.length,
                  a = t ? s - t : s,
                  i = a > 0 ? a : 0;return new Map([["mean", new Feature_1.Feature(Feature_1.Feature.Type.double, i)]]);
            }]]);
          }
        }]);

        return CyclesManager;
      }(textile_cycles_1.Cycles.Manager);

      exports.CyclesManager = CyclesManager, mixins_1.applyMixins(CyclesManager, [Feature_1.Feature.Publisher]);
    }, { "../../Feature": 77, "../../mixins": 94, "./HistogramManager": 88, "pubsub-js": 24, "textile-cycles": 30, "textile-rug": 57 }], 88: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          Feature_1 = require("../../Feature"),
          mixins_1 = require("../../mixins"),
          luxon_1 = require("luxon");var Topic;!function (s) {
        s.placesStart = "places.gps.start", s.placesTouch = "places.gps.touch", s.placesEnd = "places.gps.end", s.placesSummary = "places.gps.summary", s.placesMerge = "places.merge", s.placesRemove = "places.remove", s.tripsStart = "trips.gps.start", s.tripsTouch = "trips.gps.touch", s.tripsEnd = "trips.gps.end", s.tripsSummary = "trips.gps.summary", s.transitionsMerge = "transitions.merge", s.transitionsRemove = "transitions.remove", s.statesStart = "states.start", s.statesTouch = "states.touch", s.statesEnd = "states.end", s.eventsStart = "events.start", s.eventsEnd = "events.end";
      }(Topic = exports.Topic || (exports.Topic = {}));
      var HistogramManager = function () {
        function HistogramManager(s, e) {
          var _this38 = this;

          _classCallCheck(this, HistogramManager);

          this.histograms = s, this.configs = e;
          var _loop4 = function _loop4(_s11, _e30) {
            pubsub.subscribe(_e30.addOrCreateOn, function (t, a) {
              _this38.add(_s11, a, _e30);
            });var _iteratorNormalCompletion65 = true;
            var _didIteratorError65 = false;
            var _iteratorError65 = undefined;

            try {
              for (var _iterator65 = _e30.generateOn[Symbol.iterator](), _step65; !(_iteratorNormalCompletion65 = (_step65 = _iterator65.next()).done); _iteratorNormalCompletion65 = true) {
                var t = _step65.value;
                pubsub.subscribe(t, function (t, a) {
                  var i = _e30.getValue(a);if (!i) return;var r = _this38.histograms.get(_s11);if (!r) return;var o = r.get(a.association);o && (o.instance.generate(_s11, a.association, i.value), _this38.generate(_s11, a.association, i.value));
                });
              }
            } catch (err) {
              _didIteratorError65 = true;
              _iteratorError65 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion65 && _iterator65.return) {
                  _iterator65.return();
                }
              } finally {
                if (_didIteratorError65) {
                  throw _iteratorError65;
                }
              }
            }
          };

          var _iteratorNormalCompletion60 = true;
          var _didIteratorError60 = false;
          var _iteratorError60 = undefined;

          try {
            for (var _iterator60 = this.configs[Symbol.iterator](), _step60; !(_iteratorNormalCompletion60 = (_step60 = _iterator60.next()).done); _iteratorNormalCompletion60 = true) {
              var _ref39 = _step60.value;

              var _ref40 = _slicedToArray(_ref39, 2);

              var _s11 = _ref40[0];
              var _e30 = _ref40[1];

              _loop4(_s11, _e30);
            }
          } catch (err) {
            _didIteratorError60 = true;
            _iteratorError60 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion60 && _iterator60.return) {
                _iterator60.return();
              }
            } finally {
              if (_didIteratorError60) {
                throw _iteratorError60;
              }
            }
          }

          pubsub.subscribe(Topic.placesMerge, function (s, e) {
            var _iteratorNormalCompletion61 = true;
            var _didIteratorError61 = false;
            var _iteratorError61 = undefined;

            try {
              for (var _iterator61 = _this38.histograms.keys()[Symbol.iterator](), _step61; !(_iteratorNormalCompletion61 = (_step61 = _iterator61.next()).done); _iteratorNormalCompletion61 = true) {
                var _s12 = _step61.value;
                _this38.merge(_s12, e.updated, e.removed);
              }
            } catch (err) {
              _didIteratorError61 = true;
              _iteratorError61 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion61 && _iterator61.return) {
                  _iterator61.return();
                }
              } finally {
                if (_didIteratorError61) {
                  throw _iteratorError61;
                }
              }
            }
          }), pubsub.subscribe(Topic.placesRemove, function (s, e) {
            var _iteratorNormalCompletion62 = true;
            var _didIteratorError62 = false;
            var _iteratorError62 = undefined;

            try {
              for (var _iterator62 = _this38.histograms.keys()[Symbol.iterator](), _step62; !(_iteratorNormalCompletion62 = (_step62 = _iterator62.next()).done); _iteratorNormalCompletion62 = true) {
                var _s13 = _step62.value;
                _this38.remove(_s13, e);
              }
            } catch (err) {
              _didIteratorError62 = true;
              _iteratorError62 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion62 && _iterator62.return) {
                  _iterator62.return();
                }
              } finally {
                if (_didIteratorError62) {
                  throw _iteratorError62;
                }
              }
            }
          }), pubsub.subscribe(Topic.transitionsMerge, function (s, e) {
            var _iteratorNormalCompletion63 = true;
            var _didIteratorError63 = false;
            var _iteratorError63 = undefined;

            try {
              for (var _iterator63 = _this38.histograms.keys()[Symbol.iterator](), _step63; !(_iteratorNormalCompletion63 = (_step63 = _iterator63.next()).done); _iteratorNormalCompletion63 = true) {
                var _s14 = _step63.value;
                _this38.merge(_s14, e.updated, e.removed);
              }
            } catch (err) {
              _didIteratorError63 = true;
              _iteratorError63 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion63 && _iterator63.return) {
                  _iterator63.return();
                }
              } finally {
                if (_didIteratorError63) {
                  throw _iteratorError63;
                }
              }
            }
          }), pubsub.subscribe(Topic.transitionsRemove, function (s, e) {
            var _iteratorNormalCompletion64 = true;
            var _didIteratorError64 = false;
            var _iteratorError64 = undefined;

            try {
              for (var _iterator64 = _this38.histograms.keys()[Symbol.iterator](), _step64; !(_iteratorNormalCompletion64 = (_step64 = _iterator64.next()).done); _iteratorNormalCompletion64 = true) {
                var _s15 = _step64.value;
                _this38.remove(_s15, e);
              }
            } catch (err) {
              _didIteratorError64 = true;
              _iteratorError64 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion64 && _iterator64.return) {
                  _iterator64.return();
                }
              } finally {
                if (_didIteratorError64) {
                  throw _iteratorError64;
                }
              }
            }
          });
        }

        _createClass(HistogramManager, [{
          key: "generate",
          value: function generate(s, e, t) {
            this.publish(s, this.generators(s, e, t));
          }
        }, {
          key: "generators",
          value: function generators(s, e, t) {
            return new Map();
          }
        }, {
          key: "add",
          value: function add(s, e, t) {
            this.histograms.has(s) || this.histograms.set(s, new Map());var a = this.histograms.get(s);var i = a.get(e.association);var r = t.getValue(e, i ? i.instance.updated : void 0);if (i) {
              if (r) {
                var _iteratorNormalCompletion66 = true;
                var _didIteratorError66 = false;
                var _iteratorError66 = undefined;

                try {
                  for (var _iterator66 = r.metadata[Symbol.iterator](), _step66; !(_iteratorNormalCompletion66 = (_step66 = _iterator66.next()).done); _iteratorNormalCompletion66 = true) {
                    var _ref41 = _step66.value;

                    var _ref42 = _slicedToArray(_ref41, 2);

                    var _s16 = _ref42[0];
                    var _e31 = _ref42[1];
                    i.metadata.set(_s16, _e31);
                  }
                } catch (err) {
                  _didIteratorError66 = true;
                  _iteratorError66 = err;
                } finally {
                  try {
                    if (!_iteratorNormalCompletion66 && _iterator66.return) {
                      _iterator66.return();
                    }
                  } finally {
                    if (_didIteratorError66) {
                      throw _iteratorError66;
                    }
                  }
                }
              }
            } else i = { instance: t.create(), metadata: r ? r.metadata : new Map() }, a.set(e.association, i);i.instance.updated = e.timestamp, r && (i.instance.push(r.value, 1), i.instance.generate(s, e.association, r.value), this.generate(s, e.association, r.value));
          }
        }, {
          key: "merge",
          value: function merge(s, e, t) {
            var a = this.histograms.get(s);if (!a) return;var i = a.get(t),
                r = a.get(e);if (i) if (r) {
              var _e32 = r.instance.updated,
                  _a10 = i.instance.updated ? i.instance.updated : _e32,
                  o = _a10 ? _e32 ? _a10 > _e32 ? _a10 : _e32 : _a10 : void 0;r.instance = r.instance.merge(i.instance), r.instance.updated = o, this.remove(s, t);
            } else this.rename(s, e, t);
          }
        }, {
          key: "remove",
          value: function remove(s, e) {
            var t = this.histograms.get(s);t && t.delete(e);
          }
        }, {
          key: "rename",
          value: function rename(s, e, t) {
            var a = this.histograms.get(s);if (!a) return;var i = a.get(t);i && (a.set(e, i), this.remove(s, t));
          }
        }, {
          key: "serialize",
          value: function serialize() {
            var s = {};var _iteratorNormalCompletion67 = true;
            var _didIteratorError67 = false;
            var _iteratorError67 = undefined;

            try {
              for (var _iterator67 = this.histograms[Symbol.iterator](), _step67; !(_iteratorNormalCompletion67 = (_step67 = _iterator67.next()).done); _iteratorNormalCompletion67 = true) {
                var _ref43 = _step67.value;

                var _ref44 = _slicedToArray(_ref43, 2);

                var e = _ref44[0];
                var t = _ref44[1];
                s[e] = {};var _iteratorNormalCompletion68 = true;
                var _didIteratorError68 = false;
                var _iteratorError68 = undefined;

                try {
                  for (var _iterator68 = t[Symbol.iterator](), _step68; !(_iteratorNormalCompletion68 = (_step68 = _iterator68.next()).done); _iteratorNormalCompletion68 = true) {
                    var _ref45 = _step68.value;

                    var _ref46 = _slicedToArray(_ref45, 2);

                    var a = _ref46[0];
                    var i = _ref46[1];
                    var _t33 = {};var _iteratorNormalCompletion69 = true;
                    var _didIteratorError69 = false;
                    var _iteratorError69 = undefined;

                    try {
                      for (var _iterator69 = i.metadata[Symbol.iterator](), _step69; !(_iteratorNormalCompletion69 = (_step69 = _iterator69.next()).done); _iteratorNormalCompletion69 = true) {
                        var _ref47 = _step69.value;

                        var _ref48 = _slicedToArray(_ref47, 2);

                        var _s17 = _ref48[0];
                        var _e33 = _ref48[1];
                        _t33[_s17] = _e33;
                      }
                    } catch (err) {
                      _didIteratorError69 = true;
                      _iteratorError69 = err;
                    } finally {
                      try {
                        if (!_iteratorNormalCompletion69 && _iterator69.return) {
                          _iterator69.return();
                        }
                      } finally {
                        if (_didIteratorError69) {
                          throw _iteratorError69;
                        }
                      }
                    }

                    s[e][a] = { instance: i.instance, metadata: _t33 };
                  }
                } catch (err) {
                  _didIteratorError68 = true;
                  _iteratorError68 = err;
                } finally {
                  try {
                    if (!_iteratorNormalCompletion68 && _iterator68.return) {
                      _iterator68.return();
                    }
                  } finally {
                    if (_didIteratorError68) {
                      throw _iteratorError68;
                    }
                  }
                }
              }
            } catch (err) {
              _didIteratorError67 = true;
              _iteratorError67 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion67 && _iterator67.return) {
                  _iterator67.return();
                }
              } finally {
                if (_didIteratorError67) {
                  throw _iteratorError67;
                }
              }
            }

            return s;
          }
        }]);

        return HistogramManager;
      }();

      exports.HistogramManager = HistogramManager, mixins_1.applyMixins(HistogramManager, [Feature_1.Feature.Publisher]);
      var HistogramMixins = function () {
        function HistogramMixins() {
          _classCallCheck(this, HistogramMixins);
        }

        _createClass(HistogramMixins, [{
          key: "decay",
          value: function decay() {
            var s = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 360;
            if (this.updated) {
              var e = luxon_1.DateTime.local().diff(luxon_1.DateTime.fromISO(this.updated)).as("days"),
                  t = e / (2 * s) * 12;return e > s ? .5 : 1 - 1 / (1 + Math.exp(-(t - 6)));
            }return 1;
          }
        }]);

        return HistogramMixins;
      }();

      exports.HistogramMixins = HistogramMixins;
    }, { "../../Feature": 77, "../../mixins": 94, "luxon": 22, "pubsub-js": 24 }], 89: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var HistogramManager_1 = require("./HistogramManager"),
          LinearHistogram_1 = require("../LinearHistogram"),
          Feature_1 = require("../../Feature");var Config = LinearHistogram_1.LinearHistogram.Config,
          FrequencyConfig = LinearHistogram_1.LinearHistogram.FrequencyConfig;
      var LinearHistograms = function (_HistogramManager_1$H2) {
        _inherits(LinearHistograms, _HistogramManager_1$H2);

        _createClass(LinearHistograms, null, [{
          key: "fromJSON",
          value: function fromJSON(e) {
            if (!e || 0 === Object.keys(e).length) return new LinearHistograms(new Map());var t = new Map();var _iteratorNormalCompletion70 = true;
            var _didIteratorError70 = false;
            var _iteratorError70 = undefined;

            try {
              for (var _iterator70 = Object.keys(e)[Symbol.iterator](), _step70; !(_iteratorNormalCompletion70 = (_step70 = _iterator70.next()).done); _iteratorNormalCompletion70 = true) {
                var a = _step70.value;
                var r = e[a],
                    n = new Map();var _iteratorNormalCompletion71 = true;
                var _didIteratorError71 = false;
                var _iteratorError71 = undefined;

                try {
                  for (var _iterator71 = Object.keys(r)[Symbol.iterator](), _step71; !(_iteratorNormalCompletion71 = (_step71 = _iterator71.next()).done); _iteratorNormalCompletion71 = true) {
                    var _e34 = _step71.value;
                    var _t34 = r[_e34],
                        _a11 = _t34.instance;if (void 0 !== _a11) {
                      var _r5 = _a11.bins.data.map(function (e) {
                        var t = new LinearHistogram_1.LinearHistogram.Bin(e.center, e.count);return t.sum = e.sum, t.spread = e.spread, t;
                      }),
                          s = new LinearHistogram_1.LinearHistogram(_a11.maxBins, _r5);s.isWeighted = _a11.isWeighted, s.isAdaptive = _a11.isAdaptive, s.itemCount = _a11.itemCount, s.limits = _a11.limits, s.updated = _a11.updated;var i = _t34.metadata,
                          o = new Map();var _iteratorNormalCompletion72 = true;
                      var _didIteratorError72 = false;
                      var _iteratorError72 = undefined;

                      try {
                        for (var _iterator72 = Object.keys(i)[Symbol.iterator](), _step72; !(_iteratorNormalCompletion72 = (_step72 = _iterator72.next()).done); _iteratorNormalCompletion72 = true) {
                          var _e35 = _step72.value;
                          o.set(_e35, i[_e35]);
                        }
                      } catch (err) {
                        _didIteratorError72 = true;
                        _iteratorError72 = err;
                      } finally {
                        try {
                          if (!_iteratorNormalCompletion72 && _iterator72.return) {
                            _iterator72.return();
                          }
                        } finally {
                          if (_didIteratorError72) {
                            throw _iteratorError72;
                          }
                        }
                      }

                      var u = { instance: s, metadata: o };n.set(_e34, u);
                    }
                  }
                } catch (err) {
                  _didIteratorError71 = true;
                  _iteratorError71 = err;
                } finally {
                  try {
                    if (!_iteratorNormalCompletion71 && _iterator71.return) {
                      _iterator71.return();
                    }
                  } finally {
                    if (_didIteratorError71) {
                      throw _iteratorError71;
                    }
                  }
                }

                n.size > 0 && t.set(a, n);
              }
            } catch (err) {
              _didIteratorError70 = true;
              _iteratorError70 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion70 && _iterator70.return) {
                  _iterator70.return();
                }
              } finally {
                if (_didIteratorError70) {
                  throw _iteratorError70;
                }
              }
            }

            return new LinearHistograms(t);
          }
        }]);

        function LinearHistograms(e) {
          _classCallCheck(this, LinearHistograms);

          var t = new Map([["dwelling_durations", new Config(100, HistogramManager_1.Topic.placesEnd, [HistogramManager_1.Topic.placesTouch])], ["trip_durations", new Config(100, HistogramManager_1.Topic.tripsEnd, [HistogramManager_1.Topic.tripsTouch])], ["state_durations", new Config(100, HistogramManager_1.Topic.statesEnd, [HistogramManager_1.Topic.statesTouch])], ["visit_frequencies", new FrequencyConfig(100, HistogramManager_1.Topic.placesStart, [])], ["event_frequencies", new FrequencyConfig(100, HistogramManager_1.Topic.eventsStart, [])]]);return _possibleConstructorReturn(this, (LinearHistograms.__proto__ || Object.getPrototypeOf(LinearHistograms)).call(this, e, t));
        }

        _createClass(LinearHistograms, [{
          key: "generators",
          value: function generators(e, t, a) {
            var _this40 = this;

            return new Map([["ordered_sum", function () {
              var a = _this40.histograms.get(e);if (!a) return;var r = [];var n = 0,
                  s = 0;var _iteratorNormalCompletion73 = true;
              var _didIteratorError73 = false;
              var _iteratorError73 = undefined;

              try {
                for (var _iterator73 = a[Symbol.iterator](), _step73; !(_iteratorNormalCompletion73 = (_step73 = _iterator73.next()).done); _iteratorNormalCompletion73 = true) {
                  var _ref49 = _step73.value;

                  var _ref50 = _slicedToArray(_ref49, 2);

                  var _e36 = _ref50[0];
                  var _i7 = _ref50[1];
                  var _a12 = _i7.instance.bins.reduce(function (e, t) {
                    return e + t.sum;
                  }, 0),
                      _o3 = _a12 * _i7.instance.decay(180);r.push([_a12, _o3]), _e36 === t && (n = _a12, s = _o3);
                }
              } catch (err) {
                _didIteratorError73 = true;
                _iteratorError73 = err;
              } finally {
                try {
                  if (!_iteratorNormalCompletion73 && _iterator73.return) {
                    _iterator73.return();
                  }
                } finally {
                  if (_didIteratorError73) {
                    throw _iteratorError73;
                  }
                }
              }

              var i = r.sort(function (e, t) {
                return e[0] - t[0];
              }).findIndex(function (e) {
                return e[0] === n;
              }),
                  o = (i < 20 ? 20 - i : 0) / 20,
                  u = r.sort(function (e, t) {
                return e[1] - t[1];
              }).findIndex(function (e) {
                return e[1] === s;
              }),
                  c = (u < 20 ? 20 - u : 0) / 20;return new Map([["index", new Feature_1.Feature(Feature_1.Feature.Type.double, i)], ["normalized", new Feature_1.Feature(Feature_1.Feature.Type.double, o)], ["decayed", new Feature_1.Feature(Feature_1.Feature.Type.double, u)], ["normalizedDecay", new Feature_1.Feature(Feature_1.Feature.Type.double, c)]]);
            }]]);
          }
        }]);

        return LinearHistograms;
      }(HistogramManager_1.HistogramManager);

      exports.LinearHistograms = LinearHistograms;
    }, { "../../Feature": 77, "../LinearHistogram": 85, "./HistogramManager": 88 }], 90: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          rug = require("textile-rug"),
          textile_tags_1 = require("textile-tags"),
          Feature_1 = require("../../Feature"),
          mixins_1 = require("../../mixins"),
          HistogramManager_1 = require("./HistogramManager");
      var TagsManager = function (_textile_tags_1$Tags$) {
        _inherits(TagsManager, _textile_tags_1$Tags$);

        _createClass(TagsManager, null, [{
          key: "fromJSON",
          value: function fromJSON(e) {
            if (!e || !e.tags) return new TagsManager([]);try {
              return new TagsManager(e.tags);
            } catch (e) {
              return rug.log(e.toString(), "Error parsing TagsManager"), new TagsManager([]);
            }
          }
        }]);

        function TagsManager(e) {
          var _this41;

          _classCallCheck(this, TagsManager);

          (_this41 = _possibleConstructorReturn(this, (TagsManager.__proto__ || Object.getPrototypeOf(TagsManager)).call(this, e)), _this41), pubsub.subscribe(HistogramManager_1.Topic.placesMerge, function (e, a) {
            _this41.merge(a.updated, a.removed);
          }), pubsub.subscribe(HistogramManager_1.Topic.placesRemove, function (e, a) {
            _this41.remove(a);
          }), pubsub.subscribe("features.models.is.home", function (e, a) {
            a.type === Feature_1.Feature.Type.double && a.association && (a.value > .95 && _this41.add(a.association, a.created, !0, "home"), _this41.generate("tags", a.association, "place"));
          }), pubsub.subscribe(HistogramManager_1.Topic.placesTouch, function (e, a) {
            _this41.generate("tags", a.association, "place");
          }), pubsub.subscribe(HistogramManager_1.Topic.tripsTouch, function (e, a) {
            _this41.generate("tags", a.association, "trip");
          });return _this41;
        }

        _createClass(TagsManager, [{
          key: "generate",
          value: function generate(e, a, r) {
            this.publish(e, this.generators(e, a, r));
          }
        }, {
          key: "add",
          value: function add(e, a, r, s, t, i, u) {
            _get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "add", this).call(this, e, a, r, s), this.generate("tags", e, "place");
          }
        }, {
          key: "generators",
          value: function generators(e, a, r) {
            var _this42 = this;

            return new Map([["at", function () {
              if ("place" === r) {
                if (_get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "exists", _this42).call(_this42, "home")) {
                  var _e37 = _get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "exists", _this42).call(_this42, "home", a) ? 1 : 0;return new Map([["home", new Feature_1.Feature(Feature_1.Feature.Type.int, _e37)]]);
                }
              }
            }], ["departed", function () {
              if ("trip" === r) {
                if (_get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "exists", _this42).call(_this42, "home")) {
                  var _e38 = _get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "exists", _this42).call(_this42, "home", a) ? 1 : 0;return new Map([["home", new Feature_1.Feature(Feature_1.Feature.Type.int, _e38)]]);
                }
              }
            }]]);
          }
        }]);

        return TagsManager;
      }(textile_tags_1.Tags.Manager);

      exports.TagsManager = TagsManager, mixins_1.applyMixins(TagsManager, [Feature_1.Feature.Publisher]);
    }, { "../../Feature": 77, "../../mixins": 94, "./HistogramManager": 88, "pubsub-js": 24, "textile-rug": 57, "textile-tags": 59 }], 91: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          rug = require("textile-rug"),
          textile_transitions_1 = require("textile-transitions"),
          Feature_1 = require("../../Feature"),
          mixins_1 = require("../../mixins"),
          HistogramManager_1 = require("./HistogramManager");
      var TransitionsManager = function (_textile_transitions_) {
        _inherits(TransitionsManager, _textile_transitions_);

        _createClass(TransitionsManager, null, [{
          key: "fromJSON",
          value: function fromJSON(e) {
            if (!e || !e.transitions) return new TransitionsManager([]);try {
              return new TransitionsManager(e.transitions);
            } catch (e) {
              return rug.log(e.toString(), "Error parsing Transitions.Manager"), new TransitionsManager([]);
            }
          }
        }]);

        function TransitionsManager(e) {
          var _this43;

          _classCallCheck(this, TransitionsManager);

          (_this43 = _possibleConstructorReturn(this, (TransitionsManager.__proto__ || Object.getPrototypeOf(TransitionsManager)).call(this, e)), _this43), pubsub.subscribe(HistogramManager_1.Topic.placesMerge, function (e, r) {
            _this43.merge(r.updated, r.removed);
          }), pubsub.subscribe(HistogramManager_1.Topic.placesRemove, function (e, r) {
            _this43.remove(r);
          }), pubsub.subscribe(HistogramManager_1.Topic.tripsSummary, function (e, r) {
            var t = r,
                a = t.fromDwell ? t.fromDwell.duration / 1e3 : 0,
                n = t.duration / 1e3;_this43.add(t.from, t.to, a, n, t.end);
          }), pubsub.subscribe(HistogramManager_1.Topic.placesTouch, function (e, r) {
            _this43.generate("transitions", r.association, r.duration);
          }), pubsub.subscribe(HistogramManager_1.Topic.tripsTouch, function (e, r) {
            _this43.generate("transitions", r.association, r.duration);
          });return _this43;
        }

        _createClass(TransitionsManager, [{
          key: "generate",
          value: function generate(e, r, t) {
            this.publish(e, this.generators(e, r, t));
          }
        }, {
          key: "add",
          value: function add(e, r, t, a, n) {
            _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "add", this).call(this, e, r, t, a, n), this.generate("transitions", r, t);
          }
        }, {
          key: "generators",
          value: function generators(e, r, t) {
            var _this44 = this;

            return new Map([["inbound", function () {
              var e = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "rankInboundPercentileForPlaceId", _this44).call(_this44, r),
                  t = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "rankInboundPercentileForPlaceId", _this44).call(_this44, r, 20);if (void 0 !== e && void 0 !== t) return new Map([["rank", new Feature_1.Feature(Feature_1.Feature.Type.double, e)], ["normalized", new Feature_1.Feature(Feature_1.Feature.Type.double, t)]]);
            }], ["outbound", function () {
              var e = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "rankOutboundPercentileForPlaceId", _this44).call(_this44, r),
                  t = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "rankOutboundPercentileForPlaceId", _this44).call(_this44, r, 20);if (void 0 !== e && void 0 !== t) return new Map([["rank", new Feature_1.Feature(Feature_1.Feature.Type.double, e)], ["normalized", new Feature_1.Feature(Feature_1.Feature.Type.double, t)]]);
            }], ["centrality", function () {
              var e = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "centralityMetrics", _this44).call(_this44).get(r);if (void 0 !== e) return new Map([["degree", new Feature_1.Feature(Feature_1.Feature.Type.double, e.degree || 0)], ["eigenvector", new Feature_1.Feature(Feature_1.Feature.Type.double, e.eigenvector || 0)]]);
            }]]);
          }
        }]);

        return TransitionsManager;
      }(textile_transitions_1.Transitions.Manager);

      exports.TransitionsManager = TransitionsManager, mixins_1.applyMixins(TransitionsManager, [Feature_1.Feature.Publisher]);
    }, { "../../Feature": 77, "../../mixins": 94, "./HistogramManager": 88, "pubsub-js": 24, "textile-rug": 57, "textile-transitions": 61 }], 92: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var pubsub = require("pubsub-js"),
          rug = require("textile-rug"),
          Feature_1 = require("./Feature"),
          mixins_1 = require("./mixins"),
          HistogramManager_1 = require("./Sketches/Managers/HistogramManager"),
          luxon_1 = require("luxon");
      var StateManager = function () {
        _createClass(StateManager, null, [{
          key: "fromJSON",
          value: function fromJSON(t) {
            if (!t || !t.states || 0 === Object.keys(t.states).length) return new StateManager();try {
              var e = new Map();var _iteratorNormalCompletion74 = true;
              var _didIteratorError74 = false;
              var _iteratorError74 = undefined;

              try {
                for (var _iterator74 = Object.keys(t.states)[Symbol.iterator](), _step74; !(_iteratorNormalCompletion74 = (_step74 = _iterator74.next()).done); _iteratorNormalCompletion74 = true) {
                  var a = _step74.value;
                  var s = t.states[a];s.started && void 0 !== s.duration && void 0 !== s.active && e.set(a, s);
                }
              } catch (err) {
                _didIteratorError74 = true;
                _iteratorError74 = err;
              } finally {
                try {
                  if (!_iteratorNormalCompletion74 && _iterator74.return) {
                    _iterator74.return();
                  }
                } finally {
                  if (_didIteratorError74) {
                    throw _iteratorError74;
                  }
                }
              }

              return new StateManager(e);
            } catch (t) {
              return rug.log(t.toString(), "Error parsing StateManager"), new StateManager();
            }
          }
        }]);

        function StateManager(t) {
          _classCallCheck(this, StateManager);

          this.states = t || new Map();
        }

        _createClass(StateManager, [{
          key: "update",
          value: function update(t, e, a) {
            var s = this.states.get(t);if (s || (s = { started: a, duration: 0, active: !1 }, this.states.set(t, s)), e) {
              if (!s.active) {
                s.started = a;var _e40 = { association: t, timestamp: s.started };pubsub.publishSync(HistogramManager_1.Topic.statesStart, _e40);
              }s.active = !0, s.duration = luxon_1.DateTime.fromISO(a).diff(luxon_1.DateTime.fromISO(s.started)).as("seconds");var _e39 = { association: t, timestamp: a, duration: s.duration };pubsub.publishSync(HistogramManager_1.Topic.statesTouch, _e39);
            } else if (s.active) {
              s.active = !1;var _e41 = { association: t, timestamp: a, duration: s.duration };pubsub.publishSync(HistogramManager_1.Topic.statesEnd, _e41);
            }
          }
        }, {
          key: "generate",
          value: function generate(t) {
            this.publish(t, this.generators(t));
          }
        }, {
          key: "generators",
          value: function generators(t) {
            var e = new Map();
            var _loop5 = function _loop5(a, _t35) {
              e.set(_t35, function () {
                var t = new Map([["is_active", new Feature_1.Feature(Feature_1.Feature.Type.boolean, a.active)]]);return a.active && t.set("duration", new Feature_1.Feature(Feature_1.Feature.Type.double, a.duration)), t;
              });
            };

            var _iteratorNormalCompletion75 = true;
            var _didIteratorError75 = false;
            var _iteratorError75 = undefined;

            try {
              for (var _iterator75 = this.states[Symbol.iterator](), _step75; !(_iteratorNormalCompletion75 = (_step75 = _iterator75.next()).done); _iteratorNormalCompletion75 = true) {
                var _ref51 = _step75.value;

                var _ref52 = _slicedToArray(_ref51, 2);

                var _t35 = _ref52[0];
                var a = _ref52[1];

                _loop5(a, _t35);
              }
            } catch (err) {
              _didIteratorError75 = true;
              _iteratorError75 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion75 && _iterator75.return) {
                  _iterator75.return();
                }
              } finally {
                if (_didIteratorError75) {
                  throw _iteratorError75;
                }
              }
            }

            return e;
          }
        }, {
          key: "serialize",
          value: function serialize() {
            var t = { states: {} };var _iteratorNormalCompletion76 = true;
            var _didIteratorError76 = false;
            var _iteratorError76 = undefined;

            try {
              for (var _iterator76 = this.states[Symbol.iterator](), _step76; !(_iteratorNormalCompletion76 = (_step76 = _iterator76.next()).done); _iteratorNormalCompletion76 = true) {
                var _ref53 = _step76.value;

                var _ref54 = _slicedToArray(_ref53, 2);

                var e = _ref54[0];
                var a = _ref54[1];
                t.states[e] = a;
              }
            } catch (err) {
              _didIteratorError76 = true;
              _iteratorError76 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion76 && _iterator76.return) {
                  _iterator76.return();
                }
              } finally {
                if (_didIteratorError76) {
                  throw _iteratorError76;
                }
              }
            }

            return t;
          }
        }]);

        return StateManager;
      }();

      exports.StateManager = StateManager, mixins_1.applyMixins(StateManager, [Feature_1.Feature.Publisher]);
    }, { "./Feature": 77, "./Sketches/Managers/HistogramManager": 88, "./mixins": 94, "luxon": 22, "pubsub-js": 24, "textile-rug": 57 }], 93: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var textile_needlepoint_1 = require("textile-needlepoint"),
          luxon_1 = require("luxon");var UIApplicationState;!function (t) {
        t.active = "active", t.inactive = "inactive", t.background = "background";
      }(UIApplicationState = exports.UIApplicationState || (exports.UIApplicationState = {}));var UIBatteryState;!function (t) {
        t.unknown = "unknown", t.unplugged = "unplugged", t.charging = "charging", t.full = "full";
      }(UIBatteryState = exports.UIBatteryState || (exports.UIBatteryState = {}));var TickType;!function (t) {
        t.silentPush = "silentPush", t.gpsVisit = "gpsVisit", t.gpsRoute = "gpsRoute", t.customEvent = "customEvent";
      }(TickType = exports.TickType || (exports.TickType = {}));function getISODate(t) {
        return "string" == typeof t ? t : isNaN(t) ? void 0 : luxon_1.DateTime.fromMillis(t).toISO();
      }function getTickFrom(t) {
        if (!(t && t.id && t.timestamp && t.data)) return;var e = void 0;switch (t.data.type) {case "silent_push":
            e = TickType.silentPush;break;case "gps_visit":
            e = TickType.gpsVisit;break;case "gps_route":
            e = TickType.gpsRoute;break;case "custom_event":
            e = TickType.customEvent;break;default:
            return;}var a = void 0;switch (t.data.application_state.value) {case 0:
            a = UIApplicationState.active;break;case 1:
            a = UIApplicationState.inactive;break;case 2:
            a = UIApplicationState.background;break;default:
            return;}var i = getISODate(t.data.application_state.timestamp);if (!i) return;var o = { timestamp: i, state: a };var r = void 0;switch (t.data.battery_state.value1) {case 0:
            r = UIBatteryState.unknown;break;case 1:
            r = UIBatteryState.unplugged;break;case 2:
            r = UIBatteryState.charging;break;case 3:
            r = UIBatteryState.full;break;default:
            return;}var c = getISODate(t.data.battery_state.timestamp);if (!c) return;var n = { timestamp: c, state: r, value: t.data.battery_state.value2 },
            s = getISODate(t.timestamp_iso) || getISODate(t.timestamp);if (!s) return;var p = { id: t.id, timestamp: s, sdkVersion: t.sdk_version, type: e, applicationState: o, batteryState: n };if (t.data.wifi_record) {
          var _e42 = getISODate(t.data.wifi_record.timestamp);if (!_e42) return;p.wifiRecord = { timestamp: _e42, bssid: t.data.wifi_record.bssid, ssid: t.data.wifi_record.ssid };
        }if (t.data.activity_records) {
          p.activityRecords = [];var _iteratorNormalCompletion77 = true;
          var _didIteratorError77 = false;
          var _iteratorError77 = undefined;

          try {
            for (var _iterator77 = t.data.activity_records[Symbol.iterator](), _step77; !(_iteratorNormalCompletion77 = (_step77 = _iterator77.next()).done); _iteratorNormalCompletion77 = true) {
              var _e43 = _step77.value;
              var _t36 = getISODate(_e43.timestamp);if (!_t36) continue;_e43.timestamp = _t36;var _a13 = _e43.value && void 0 !== _e43.value.length ? textile_needlepoint_1.Motion.ActivityRecord.fromCompactJSON(_e43) : textile_needlepoint_1.Motion.ActivityRecord.fromJSON(_e43);_a13 && p.activityRecords.push(_a13);
            }
          } catch (err) {
            _didIteratorError77 = true;
            _iteratorError77 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion77 && _iterator77.return) {
                _iterator77.return();
              }
            } finally {
              if (_didIteratorError77) {
                throw _iteratorError77;
              }
            }
          }
        }var u = t.data.data;switch (p.type) {case TickType.gpsVisit:
            if (!(u && u.action && u.coordinate && u.horizontal_accuracy)) return;var _t37 = void 0;var _e44 = u.action.type,
                _a14 = getISODate(u.action.primary_timestamp),
                _i8 = getISODate(u.action.secondary_timestamp);if (!_a14) return;switch (_e44) {case "arrive":
                _t37 = { type: textile_needlepoint_1.VisitAction.Type.arrive, arrivalTime: _a14 };break;case "depart":
                if (!_i8) return;_t37 = { type: textile_needlepoint_1.VisitAction.Type.depart, arrivalTime: _i8, departureTime: _a14 };break;default:
                return;}p.gpsVisit = { action: _t37, location: { timestamp: _a14, latitude: u.coordinate[1], longitude: u.coordinate[0], horizontalAccuracy: u.horizontal_accuracy } };break;case TickType.gpsRoute:
            if (!u || !u.location || !u.timestamp) return;if (!getISODate(u.location.timestamp)) return;var _o4 = { timestamp: u.location.timestamp, latitude: u.location.coordinate[1], longitude: u.location.coordinate[0], horizontalAccuracy: u.location.horizontal_accuracy, verticalAccuracy: u.location.vertical_accuracy, altitude: u.location.altitude, course: u.location.course, speed: u.location.speed, floor: u.location.floor },
                _r6 = getISODate(u.timestamp);if (!_r6) return;p.gpsRoute = { timestamp: _r6, location: _o4 };break;case TickType.customEvent:
            if (!u || !u.name || !u.timestamp) return;var _c = getISODate(u.timestamp);if (!_c) return;p.customEvent = { timestamp: _c, name: u.name };}return p;
      }exports.getTickFrom = getTickFrom;
    }, { "luxon": 22, "textile-needlepoint": 33 }], 94: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });function applyMixins(e, p) {
        p.forEach(function (p) {
          Object.getOwnPropertyNames(p.prototype).forEach(function (t) {
            e.prototype[t] = p.prototype[t];
          });
        });
      }exports.applyMixins = applyMixins;
    }, {}], 95: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug");function _save(e) {
        var i = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : !1;
        var a = void 0;try {
          a = JSON.stringify({ gpsManager: e.gpsManager, wifiManager: e.wifiManager, wifiVisits: e.wifiVisits, stateManager: e.stateManager.serialize(), places: e.places, transitions: e.transitions, circularHistograms: e.circularHistograms.serialize(), linearHistograms: e.linearHistograms.serialize() }, void 0, i ? 4 : 0);
        } catch (e) {
          rug.log(e);
        }if (a) return "function" == typeof __save && __save(a), a;
      }exports.default = _save;
    }, { "textile-rug": 57 }], 96: [function (require, module, exports) {
      "use strict";
      Object.defineProperty(exports, "__esModule", { value: !0 });var rug = require("textile-rug");function _stream(e) {
        var t = void 0;try {
          t = JSON.stringify(e);
        } catch (e) {
          rug.log(e);
        }if (t) if ("function" == typeof __stream) __stream(t);else {
          var _t38 = [];var _iteratorNormalCompletion78 = true;
          var _didIteratorError78 = false;
          var _iteratorError78 = undefined;

          try {
            for (var _iterator78 = e.keys()[Symbol.iterator](), _step78; !(_iteratorNormalCompletion78 = (_step78 = _iterator78.next()).done); _iteratorNormalCompletion78 = true) {
              var r = _step78.value;
              _t38.push(r);
            }
          } catch (err) {
            _didIteratorError78 = true;
            _iteratorError78 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion78 && _iterator78.return) {
                _iterator78.return();
              }
            } finally {
              if (_didIteratorError78) {
                throw _iteratorError78;
              }
            }
          }

          rug.log(_t38.length > 0 ? _t38.join(",") : "empty", "Mock stream");
        }
      }exports.default = _stream;
    }, { "textile-rug": 57 }] }, {}, [1])(1);
});
