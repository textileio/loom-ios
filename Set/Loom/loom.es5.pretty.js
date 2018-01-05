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

      Object.defineProperty(exports, "__esModule", { value: true });
      var rug = require("textile-rug");
      var Loom_1 = require("./src/Loom");
      function start(jsonString) {
        rug.log("Loom started");
        var json = {};
        if (jsonString) {
          json = JSON.parse(jsonString);
        }
        return new Loom_1.default(json);
      }
      exports.start = start;
    }, { "./src/Loom": 79, "textile-rug": 57 }], 2: [function (require, module, exports) {
      'use strict';

      var nop = function nop() {};

      // Make backwards pass derivative functions for both scalar and tensor
      //    operations using the same source code.

      function makeUnaryDerivatives(code) {
        if (code === undefined) {
          return { scalar: nop, tensor: nop };
        } else {
          return {
            scalar: new Function('_x', ['var x = _x.x;', 'var out = this.x;', '_x.dx += (' + code + ') * this.dx;'].join('\n')),
            tensor: new Function('_x', ['var n = _x.x.length;', 'while (n--) {', '	var x = _x.x.data[n];', '	var out = this.x.data[n];', '   _x.dx.data[n] += (' + code + ') * this.dx.data[n];', '}'].join('\n'))
          };
        }
      }

      function makeBinaryDerivatives(code1, code2) {
        if (code1 === undefined && code2 === undefined) {
          return { scalar: [nop, nop], tensor: [nop, nop] };
        } else {
          return {
            scalar: [
            // First arg is definitely a Node, second may or may not be
            new Function('_x', '_y', ['var x = _x.x;', 'var y = (typeof _y === "number") ? _y : _y.x;', 'var out = this.x;', '_x.dx += (' + code1 + ') * this.dx;'].join('\n')),
            // Second arg is definitely a Node, first may or may not be
            new Function('_x', '_y', ['var x = (typeof _x === "number") ? _x : _x.x;', 'var y = _y.x;', 'var out = this.x;', '_y.dx += (' + code2 + ') * this.dx;'].join('\n'))],
            // To match the implementations of the methods on Tensor objects,
            //    the second argument might be a scalar or a Tensor.
            tensor: [
            // First arg is definitely a Node, second may or may not be
            new Function('_x', '_y', ['var _xx = _x.x;', 'var _yx = _y.x || _y;', 'var n = _xx.length;',
            // y is a scalar
            'if (typeof _yx === "number") {', '	while (n--) {', '		var x = _xx.data[n];', '		var y = _yx;', '		var out = this.x.data[n];', '	   _x.dx.data[n] += (' + code1 + ') * this.dx.data[n];', '	}',
            // y is a tensor 
            '} else {', '	while (n--) {', '		var x = _xx.data[n];', '		var y = _yx.data[n];', '		var out = this.x.data[n];', '	   _x.dx.data[n] += (' + code1 + ') * this.dx.data[n];', '	}', '}'].join('\n')),
            // Second arg is definitely a Node, first may or may not be
            new Function('_x', '_y', ['var _xx = _x.x || _x;', 'var _yx = _y.x;', 'var n = _xx.length;',
            // y is a scalar
            'if (typeof _yx === "number") {', '	while (n--) {', '		var x = _xx.data[n];', '		var y = _yx;', '		var out = this.x.data[n];', '	   _y.dx += (' + code2 + ') * this.dx.data[n];', '	}',
            // y is a tensor
            '} else {', '	while (n--) {', '		var x = _xx.data[n];', '		var y = _yx.data[n];', '		var out = this.x.data[n];', '	   _y.dx.data[n] += (' + code2 + ') * this.dx.data[n];', '	}', '}'].join('\n'))]
          };
        }
      }

      var d = {};

      d.neg = makeUnaryDerivatives('-1');
      d.add = makeBinaryDerivatives('1', '1');
      d.sub = makeBinaryDerivatives('1', '-1');
      d.mul = makeBinaryDerivatives('y', 'x');
      d.div = makeBinaryDerivatives('1/y', '-x/(y*y)');
      d.sqrt = makeUnaryDerivatives('1/(2*out)');
      d.exp = makeUnaryDerivatives('out');
      d.log = makeUnaryDerivatives('1/x');
      d.pow = makeBinaryDerivatives('y*Math.pow(x,y-1)', 'Math.log(x)*out');
      d.sin = makeUnaryDerivatives('Math.cos(x)');
      d.cos = makeUnaryDerivatives('-Math.sin(x)');
      d.tan = makeUnaryDerivatives('1 + out*out');
      d.asin = makeUnaryDerivatives('1 / Math.sqrt(1 - x*x)');
      d.acos = makeUnaryDerivatives('-1 / Math.sqrt(1 - x*x)');
      d.atan = makeUnaryDerivatives('1 / (1 + x*x)');
      d.atan2 = makeBinaryDerivatives('y/(x*x + y*y)', '-x/(x*x + y*y)');
      d.sinh = makeUnaryDerivatives('Math.cosh(x)');
      d.cosh = makeUnaryDerivatives('Math.sinh(x)');
      d.tanh = makeUnaryDerivatives('1 - out*out');
      d.asinh = makeUnaryDerivatives('1 / Math.sqrt(x*x + 1)');
      d.acosh = makeUnaryDerivatives('1 / Math.sqrt(x*x - 1)');
      d.atanh = makeUnaryDerivatives('1 / (1 - x*x)');
      d.sigmoid = makeUnaryDerivatives('out * (1 - out)');
      d.abs = makeUnaryDerivatives('x >= 0 ? 1 : -1');

      // Functions with no derivative
      d.floor = makeUnaryDerivatives();
      d.ceil = makeUnaryDerivatives();
      d.round = makeUnaryDerivatives();
      d.min = makeBinaryDerivatives();
      d.max = makeBinaryDerivatives();

      module.exports = d;
    }, {}], 3: [function (require, module, exports) {
      'use strict';

      var assert = require('assert');
      var graph = require('./graph.js');
      var Node = graph.Node;
      var Tensor = require('../tensor.js');

      function checkOutputType(OutputType) {
        assert(OutputType === Tensor || OutputType === Number, "Attempting to create AD function with invalid output type '" + OutputType + "'; valid options are 'Number' and 'Tensor'");
      }

      // Create a new unary AD primitive function
      // opts must contain:
      //    - OutputType: Number or Tensor
      //    - name: name of the operator
      //    - forward: Function taking number input, computes number output.
      //    - backward: Function taking Node input, computes derivative.
      //      Output node available as 'this'.
      function newUnaryFunction(opts) {
        var OutputType = opts.OutputType;
        var name = opts.name;
        var forward = opts.forward;
        var backward = opts.backward;
        checkOutputType(OutputType);

        var NodeType = OutputType === Tensor ? graph.TensorNode : graph.ScalarNode;

        function bw() {
          backward.call(this, this.inputs[0]);
        }

        return function (x) {
          if (x instanceof Node) {
            var inputs = [x];
            return new NodeType(forward(x.x), inputs, inputs, bw, name);
          } else {
            return forward(x);
          }
        };
      }

      // Create a new binary AD primitive function
      // opts must contain:
      //    - OutputType: Number or Tensor
      //    - name: name of the operator
      //    - forward: Function taking number inputs, computes number output.
      //    - backward1: Function taking (Node, number) inputs, computes derivative
      //      of first input. Output node available as 'this'.
      //    - backward2: Function taking (number, Node) inputs, computes derivative
      //      of second input. Output node available as 'this'.
      function newBinaryFunction(opts) {
        var OutputType = opts.OutputType;
        var name = opts.name;
        var forward = opts.forward;
        var backward1 = opts.backward1;
        var backward2 = opts.backward2;
        checkOutputType(OutputType);

        var NodeType = OutputType === Tensor ? graph.TensorNode : graph.ScalarNode;

        function backward11() {
          backward1.call(this, this.inputs[0], this.inputs[1].x);
          backward2.call(this, this.inputs[0].x, this.inputs[1]);
        }
        function backward10() {
          backward1.call(this, this.inputs[0], this.inputs[1]);
        }
        function backward01() {
          backward2.call(this, this.inputs[0], this.inputs[1]);
        }

        return function (x, y) {
          var xIsNode = x instanceof Node;
          var yIsNode = y instanceof Node;
          if (xIsNode && yIsNode) {
            var inputs = [x, y];
            return new NodeType(forward(x.x, y.x), inputs, inputs, backward11, name);
          } else if (xIsNode) {
            return new NodeType(forward(x.x, y), [x], [x, y], backward10, name);
          } else if (yIsNode) {
            return new NodeType(forward(x, y.x), [y], [x, y], backward01, name);
          } else {
            return forward(x, y);
          }
        };
      }

      // Create a new arbitrary AD primitive function
      // opts must contain:
      //    - OutputType: Number or Tensor
      //    - name: name of the operator
      //    - forward: Function taking Node and number inputs, computes number
      //      output.
      //    - backward: Function taking Node and number inputs, computes
      //      derivatives for all Node inputs. Output Node is available as 'this'.
      //    - getParents: Function taking Node and number inputs, returns a list
      //      of all Node inputs.
      function newFunction(opts) {
        var OutputType = opts.OutputType;
        var name = opts.name;
        var forward = opts.forward;
        var backward = opts.backward;
        var getParents = opts.getParents;
        checkOutputType(OutputType);

        var NodeType = OutputType === Tensor ? graph.TensorNode : graph.ScalarNode;

        function bw() {
          backward.apply(this, this.inputs);
        }

        return function () {
          var output = forward.apply(null, arguments);
          var parents = getParents.apply(null, arguments);
          // https://github.com/petkaantonov/bluebird/wiki/Optimization-killers#3-managing-arguments
          var inputs = new Array(arguments.length);
          for (var i = 0; i < inputs.length; ++i) {
            inputs[i] = arguments[i];
          }
          var n = parents.length;
          if (n === 0) {
            return output;
          } else {
            return new NodeType(output, parents, inputs, bw, name);
          }
        };
      }

      // 'getParents' implementation suitable for functions which take an array or
      //    a variable number of args, all of which might be Nodes.
      function naryGetParents() {
        var args = arguments.length === 1 && arguments[0] instanceof Array ? arguments[0] : arguments;
        var p = [];
        var n = args.length;
        while (n--) {
          var arg = args[n];
          if (arg instanceof Node) {
            p.push(arg);
          }
        }
        return p;
      }

      // Lifting functions which take numbers but don't return numbers to also work
      //    on Nodes.
      function liftUnaryFunction(f) {
        return function (x) {
          return f(x instanceof Node ? x.x : x);
        };
      }
      function liftBinaryFunction(f) {
        return function (x, y) {
          var xprim = x instanceof Node ? x.x : x;
          var yprim = y instanceof Node ? y.x : y;
          return f(xprim, yprim);
        };
      }

      module.exports = {
        newUnaryFunction: newUnaryFunction,
        newBinaryFunction: newBinaryFunction,
        newFunction: newFunction,
        naryGetParents: naryGetParents,
        liftUnaryFunction: liftUnaryFunction,
        liftBinaryFunction: liftBinaryFunction
      };
    }, { "../tensor.js": 18, "./graph.js": 5, "assert": 20 }], 4: [function (require, module, exports) {
      'use strict';

      var Tensor = require('../tensor.js');
      var graph = require('./graph.js');
      var Node = graph.Node;
      var func = require('./func.js');
      var derivs = require('./derivatives.js');

      var Scalar = Number;

      // Additional scalar functions 'missing' from Math
      Math.sigmoid = function (x) {
        return 1 / (1 + Math.exp(-x));
      };

      // Scalar & tensor operators and math functions -------------------------------

      function makeFunctions(OutputType) {

        var fns = {};

        // Define which backwards derivatives we'll use for the given OutputType
        function backward(derivFns) {
          return OutputType === Tensor ? derivFns.tensor : derivFns.scalar;
        }

        var namePrefix = OutputType === Scalar ? 'scalar.' : 'tensor.';

        // Lifted unary operators
        var unops = {
          neg: OutputType === Tensor ? function (x) {
            return x.neg();
          } : function (x) {
            return -x;
          }
        };
        for (var op in unops) {
          fns[op] = func.newUnaryFunction({
            OutputType: OutputType,
            name: namePrefix + op,
            forward: unops[op],
            backward: backward(derivs[op])
          });
        }

        // Lifted binary operators
        var binops = {
          add: OutputType === Tensor ? function (x, y) {
            return x.add(y);
          } : function (x, y) {
            return x + y;
          },
          sub: OutputType === Tensor ? function (x, y) {
            return x.sub(y);
          } : function (x, y) {
            return x - y;
          },
          mul: OutputType === Tensor ? function (x, y) {
            return x.mul(y);
          } : function (x, y) {
            return x * y;
          },
          div: OutputType === Tensor ? function (x, y) {
            return x.div(y);
          } : function (x, y) {
            return x / y;
          }
        };
        for (var op in binops) {
          fns[op] = func.newBinaryFunction({
            OutputType: OutputType,
            name: namePrefix + op,
            forward: binops[op],
            backward1: backward(derivs[op])[0],
            backward2: backward(derivs[op])[1]
          });
        }

        // Lifted Math functions
        var unaryFns = ['floor', 'ceil', 'round', 'sqrt', 'exp', 'log', 'abs', 'sin', 'cos', 'tan', 'asin', 'acos', 'atan', 'sinh', 'cosh', 'tanh', 'asinh', 'acosh', 'atanh', 'sigmoid'];
        var binaryFns = ['pow', 'min', 'max', 'atan2'];
        for (var i = 0; i < unaryFns.length; i++) {
          var fnname = unaryFns[i];
          var forward = OutputType === Tensor ? new Function('x', 'return x.' + fnname + '();') : new Function('x', 'return Math.' + fnname + '(x);');
          fns[fnname] = func.newUnaryFunction({
            OutputType: OutputType,
            name: namePrefix + fnname,
            forward: forward,
            backward: backward(derivs[fnname])
          });
        }
        for (var i = 0; i < binaryFns.length; i++) {
          var fnname = binaryFns[i];
          var forward = OutputType === Tensor ? new Function('x', 'y', 'return x.' + fnname + '(y);') : new Function('x', 'y', 'return Math.' + fnname + '(x, y);');
          fns[fnname] = func.newBinaryFunction({
            OutputType: OutputType,
            name: namePrefix + fnname,
            forward: forward,
            backward1: backward(derivs[fnname])[0],
            backward2: backward(derivs[fnname])[1]
          });
        }

        // NaN and infinity checks
        fns.isNaN = OutputType === Scalar ? func.liftUnaryFunction(isNaN) : func.liftUnaryFunction(function (t) {
          return t.isNaN();
        });
        fns.isFinite = OutputType === Scalar ? func.liftUnaryFunction(isFinite) : func.liftUnaryFunction(function (t) {
          return t.isFinite();
        });

        return fns;
      }

      var fns = {
        scalar: makeFunctions(Scalar),
        tensor: makeFunctions(Tensor)
      };

      // Re-export Math constants etc.
      Object.getOwnPropertyNames(Math).forEach(function (p) {
        if (!fns.scalar.hasOwnProperty(p)) {
          fns.scalar[p] = Math[p];
        }
      });

      // Also lift scalar comparators -----------------------------------------------

      fns.scalar.eq = func.liftBinaryFunction(function (x, y) {
        return x == y;
      });

      fns.scalar.neq = func.liftBinaryFunction(function (x, y) {
        return x != y;
      });

      fns.scalar.peq = func.liftBinaryFunction(function (x, y) {
        return x === y;
      });

      fns.scalar.pneq = func.liftBinaryFunction(function (x, y) {
        return x !== y;
      });

      fns.scalar.gt = func.liftBinaryFunction(function (x, y) {
        return x > y;
      });

      fns.scalar.lt = func.liftBinaryFunction(function (x, y) {
        return x < y;
      });

      fns.scalar.geq = func.liftBinaryFunction(function (x, y) {
        return x >= y;
      });

      fns.scalar.leq = func.liftBinaryFunction(function (x, y) {
        return x <= y;
      });

      // Linear Algebra  -----------------------------------------------------


      fns.tensor.transpose = func.newUnaryFunction({
        OutputType: Tensor,
        name: 'transpose',
        forward: function forward(a) {
          return a.transpose();
        },
        backward: function backward(a) {
          var h = this.x.dims[0];
          var w = this.x.dims[1];
          for (var i = 0; i < h; i++) {
            for (var j = 0; j < w; j++) {
              a.dx.data[j * h + i] += this.dx.data[i * w + j];
            }
          }
        }
      });

      fns.tensor.diagonal = func.newUnaryFunction({
        OutputType: Tensor,
        name: 'diagonal',
        forward: function forward(a) {
          return a.diagonal();
        },
        backward: function backward(a) {
          var n = a.dx.dims[0];
          for (var i = 0; i < n; i++) {
            a.dx.data[i] += this.dx.data[i * (n + 1)];
          }
        }
      });

      fns.tensor.inverse = func.newUnaryFunction({
        OutputType: Tensor,
        name: 'inverse',
        forward: function forward(A) {
          return A.inverse();
        },
        backward: function backward(A) {
          var xT = this.x.transpose();
          A.dx = A.dx.add(xT.dot(this.dx).dot(xT).neg());
        }
      });

      fns.tensor.determinant = func.newUnaryFunction({
        OutputType: Number,
        name: 'determinant',
        forward: function forward(A) {
          return A.determinant();
        },
        backward: function backward(A) {
          // A is square matrix.
          // Assume A is invertable.
          var n = A.x.dims[0];
          var invA = A.x.inverse();
          for (var i = 0; i < n; i++) {
            for (var j = 0; j < n; j++) {
              A.dx.data[i * n + j] += this.x * this.dx * invA.data[j * n + i];
            }
          }
        }
      });

      fns.tensor.dot = func.newBinaryFunction({
        OutputType: Tensor,
        name: 'dot',
        forward: function forward(a, b) {
          return a.dot(b);
        },
        backward1: function backward1(A, B) {
          var Ap = ad.value(A);
          var Bp = ad.value(B);

          var Ah = Ap.dims[0];
          var Aw = Ap.dims[1];
          var Bw = Bp.dims[1];
          var wout = Bw;

          for (var l = 0; l < Ah; l++) {
            for (var m = 0; m < Aw; m++) {
              var z = 0;
              for (var j = 0; j < wout; j++) {
                z += this.dx.data[l * wout + j] * Bp.data[m * Bw + j];
              }
              A.dx.data[l * Aw + m] += z;
            }
          }
        },
        backward2: function backward2(A, B) {
          var Ap = ad.value(A);
          var Bp = ad.value(B);

          var Ah = Ap.dims[0];
          var Aw = Ap.dims[1];
          var Bh = Bp.dims[0];
          var Bw = Bp.dims[1];
          var wout = Bw;

          for (var l = 0; l < Bh; l++) {
            for (var m = 0; m < Bw; m++) {
              var z = 0;
              for (var i = 0; i < Ah; i++) {
                z += this.dx.data[i * wout + m] * Ap.data[i * Aw + l];
              }
              B.dx.data[l * Bw + m] += z;
            }
          }
        }
      });

      // Smith, Stephen P. "Differentiation of the Cholesky algorithm."
      // Journal of Computational and Graphical Statistics 4.2 (1995):
      // 134-147.
      fns.tensor.cholesky = func.newUnaryFunction({
        OutputType: Tensor,
        name: 'cholesky',
        forward: function forward(x) {
          return x.cholesky();
        },
        backward: function backward(x) {
          var i, j, k;
          var L = this;
          var dL = this.dx.tril();
          var n = L.x.dims[0];
          for (k = n - 1; k >= 0; k--) {
            for (j = k + 1; j < n; j++) {
              for (i = j; i < n; i++) {
                dL.data[i * n + k] -= dL.data[i * n + j] * L.x.data[j * n + k];
                dL.data[j * n + k] -= dL.data[i * n + j] * L.x.data[i * n + k];
              }
            }
            for (j = k + 1; j < n; j++) {
              dL.data[j * n + k] /= L.x.data[k * n + k];
              dL.data[k * n + k] -= dL.data[j * n + k] * L.x.data[j * n + k];
            }
            dL.data[k * n + k] /= 2 * L.x.data[k * n + k];
          }
          x.dx.addeq(dL);
        }
      });

      // Tensor reductions  -----------------------------------------------------


      fns.tensor.sumreduce = func.newUnaryFunction({
        OutputType: Scalar,
        name: 'sumreduce',
        forward: function forward(t) {
          return t.sumreduce();
        },
        backward: function backward(t) {
          var n = t.dx.data.length;
          while (n--) {
            t.dx.data[n] += this.dx;
          }
        }
      });

      fns.tensor.allreduce = func.liftUnaryFunction(function (t) {
        return t.allreduce();
      });

      fns.tensor.anyreduce = func.liftUnaryFunction(function (t) {
        return t.anyreduce();
      });

      // TODO: min/max?


      // Scalar/tensor shaping operations ---------------------------------------


      // Select one entry out of a tensor (by linear indexing)
      fns.tensor.get = func.newFunction({
        OutputType: Scalar,
        name: 'tensor.get',
        forward: function forward(t, i) {
          return t instanceof Node ? t.x.data[i] : t.data[i];
        },
        backward: function backward(t, i) {
          if (t instanceof Node) {
            t.dx.data[i] += this.dx;
          }
        },
        getParents: function getParents(t, i) {
          return t instanceof Node ? [t] : [];
        }
      });

      // Split a tensor into an array of its scalar entries
      fns.tensor.toScalars = function (t) {
        var n = t instanceof Node ? t.x.length : t.length;
        var s = new Array(n);
        while (n--) {
          s[n] = fns.tensor.get(t, n);
        }
        return s;
      };

      // Select a subtensor from a larger tensor
      // TODO: Eventually implement this as a view into existing storage,
      //    probably using refClone (+ other new stuff)
      fns.tensor.range = func.newFunction({
        OutputType: Tensor,
        name: 'tensor.range',
        forward: function forward(t, start, end) {
          t = t instanceof Node ? t.x : t;
          var n = end - start;
          var tn = new Tensor([n]);
          while (n--) {
            var i = start + n;
            tn.data[n] = t.data[i];
          }
          return tn;
        },
        backward: function backward(t, start, end) {
          if (t instanceof Node) {
            var n = end - start;
            while (n--) {
              var i = start + n;
              t.dx.data[i] += this.dx.data[n];
            }
          }
        },
        getParents: function getParents(t, start, end) {
          return t instanceof Node ? [t] : [];
        }
      });

      // Split a tensor into multiple smaller tensors
      fns.tensor.split = function (t, lengths) {
        var ts = new Array(lengths.length);
        var start = 0;
        for (var i = 0; i < lengths.length; i++) {
          var l = lengths[i];
          ts[i] = fns.tensor.range(t, start, start + l);
          start += l;
        }
        return ts;
      };

      // Concatentate multiple scalars into a tensor
      // Can either take an array of scalars or a variable number of arguments
      fns.tensor.fromScalars = func.newFunction({
        OutputType: Tensor,
        name: 'tensor.fromScalars',
        forward: function forward() {
          var args = arguments.length === 1 && arguments[0] instanceof Array ? arguments[0] : arguments;
          var n = args.length;
          var t = new Tensor([n]);
          while (n--) {
            var arg = args[n];
            t.data[n] = arg instanceof Node ? arg.x : arg;
          }
          return t;
        },
        backward: function backward() {
          var args = arguments.length === 1 && arguments[0] instanceof Array ? arguments[0] : arguments;
          var n = args.length;
          while (n--) {
            var arg = args[n];
            if (arg instanceof Node) {
              arg.dx += this.dx.data[n];
            }
          }
        },
        getParents: func.naryGetParents
      });

      // Concatentate multiple tensors into one big tensor
      // Can either take an array of tensors or a variable number of arguments
      // TODO: Eventually implement this as views into multiple storages?
      fns.tensor.concat = func.newFunction({
        OutputType: Tensor,
        name: 'tensor.concat',
        forward: function forward() {
          var args = arguments.length === 1 && arguments[0] instanceof Array ? arguments[0] : arguments;
          var n = args.length;
          var size = 0;
          while (n--) {
            var arg = args[n];
            var tn = arg instanceof Node ? arg.x : arg;
            size += tn.length;
          }
          var t = new Tensor([size]);
          n = args.length;
          var i = 0;
          for (var j = 0; j < n; j++) {
            var arg = args[j];
            var tn = arg instanceof Node ? arg.x : arg;
            t.copy(tn, i);
            i += tn.length;
          }
          return t;
        },
        backward: function backward() {
          var args = arguments.length === 1 && arguments[0] instanceof Array ? arguments[0] : arguments;
          var n = args.length;
          var i = 0;
          for (var j = 0; j < n; j++) {
            var arg = args[j];
            if (arg instanceof Node) {
              var tn = arg;
              var len = tn.dx.length;
              while (len--) {
                tn.dx.data[len] += this.dx.data[i + len];
              }
              i += tn.dx.length;
            } else i += arg.length;
          }
        },
        getParents: func.naryGetParents
      });

      // Reshape a tensor
      // Creates a new TensorNode whose x and dx fields are refClones
      //    of the corresponding fields on the input node.
      fns.tensor.reshape = function (t, dims) {
        if (t instanceof Node) {
          var node = t.refClone();
          node.x.reshape(dims);
          node.dx.reshape(dims);
          return node;
        } else {
          var ref = t.refClone();
          ref.reshape(dims);
          return ref;
        }
      };

      // Misc. ----------------------------------------------------------------------


      // Sum an arbitrary number of scalars
      // Can either take an array of scalars or a variable number of arguments
      fns.scalar.sum = func.newFunction({
        OutputType: Scalar,
        name: 'scalar.sum',
        forward: function forward() {
          var args = arguments.length === 1 && arguments[0] instanceof Array ? arguments[0] : arguments;
          var thesum = 0;
          var n = args.length;
          while (n--) {
            var arg = args[n];
            var x = arg instanceof Node ? arg.x : arg;
            thesum += x;
          }
          return thesum;
        },
        backward: function backward() {
          var args = arguments.length === 1 && arguments[0] instanceof Array ? arguments[0] : arguments;
          var n = args.length;
          while (n--) {
            var arg = args[n];
            if (arg instanceof Node) {
              arg.dx += this.dx;
            }
          }
        },
        getParents: func.naryGetParents
      });

      // http://stats.stackexchange.com/questions/79454/softmax-layer-in-a-neural-network
      fns.tensor.softmax = func.newUnaryFunction({
        OutputType: Tensor,
        name: 'tensor.softmax',
        forward: function forward(t) {
          return t.softmax();
        },
        backward: function backward(t) {
          // For each input entry, accumulate partial derivatives
          //    for each output entry
          var n = t.dx.data.length;
          var s = 0;
          for (var i = 0; i < n; i++) {
            s += this.x.data[i] * this.dx.data[i];
          }
          for (var j = 0; j < n; j++) {
            t.dx.data[j] += this.x.data[j] * (this.dx.data[j] - s);
          }
        }
      });

      module.exports = fns;
    }, { "../tensor.js": 18, "./derivatives.js": 2, "./func.js": 3, "./graph.js": 5 }], 5: [function (require, module, exports) {
      'use strict';

      var Tensor = require('../tensor.js');

      // Base class for all compute graph nodes
      function Node(x, parents, inputs, backward, name) {
        this.x = x;
        this.parents = parents;
        this.inputs = inputs;
        if (backward !== undefined) this.backward = backward;
        this.outDegree = 0;
        this.name = name || 'node';
      }
      Node.prototype.copy = function (other) {
        this.x = other.x;
        this.parents = other.parents;
        this.inputs = other.inputs;
        if (other.backward !== undefined) this.backward = other.backward;
        this.outDegree = other.outDegree;
        this.name = other.name;
      };
      Node.prototype.clone = function () {
        var node = Object.create(Node.prototype);
        node.copy(this);
        return node;
      };
      Node.prototype.computeOutDegree = function () {
        var stack = [this];
        while (stack.length > 0) {
          var node = stack.pop();
          node.outDegree++;
          if (node.outDegree === 1) {
            var n = node.parents.length;
            while (n--) {
              stack.push(node.parents[n]);
            }
          }
        }
      };
      Node.prototype.backpropRec = function () {
        var stack = [this];
        while (stack.length > 0) {
          var node = stack.pop();
          node.outDegree--;
          if (node.outDegree === 0) {
            node.backward();
            var n = node.parents.length;
            while (n--) {
              stack.push(node.parents[n]);
            }
          }
        }
      };
      Node.prototype.zeroDerivativesRec = function () {
        var stack = [this];
        while (stack.length > 0) {
          var node = stack.pop();
          node.outDegree--;
          if (node.outDegree === 0) {
            node.zeroDerivativesImpl();
            var n = node.parents.length;
            while (n--) {
              stack.push(node.parents[n]);
            }
          }
        }
      };
      Node.prototype.zeroDerivatives = function () {
        this.computeOutDegree();
        this.zeroDerivativesRec();
      };
      // By default, backward does nothing
      Node.prototype.backward = function () {};

      // Base class for all nodes with scalar output
      function ScalarNode(x, parents, inputs, backward, name) {
        Node.call(this, x, parents, inputs, backward, name || 'scalarNode');
        this.dx = 0;
      }
      ScalarNode.prototype = Object.create(Node.prototype);
      ScalarNode.prototype.copy = function (other) {
        Node.prototype.copy.call(this, other);
        this.dx = other.dx;
      };
      ScalarNode.prototype.clone = function () {
        var node = Object.create(ScalarNode.prototype);
        node.copy(this);
        return node;
      };
      ScalarNode.prototype.backprop = function () {
        this.dx = 1;
        this.computeOutDegree();
        this.backpropRec();
      };
      ScalarNode.prototype.zeroDerivativesImpl = function () {
        this.dx = 0;
      };

      // Base class for all nodes with tensor output
      function TensorNode(x, parents, inputs, backward, name) {
        Node.call(this, x, parents, inputs, backward, name || 'tensorNode');
        this.dx = new Tensor(x.dims);
      }
      TensorNode.prototype = Object.create(Node.prototype);
      TensorNode.prototype.copy = function (other) {
        Node.prototype.copy.call(this, other);
        this.x = other.x.clone();
        this.dx = other.dx.clone();
      };
      TensorNode.prototype.clone = function () {
        var node = Object.create(Tensor.prototype);
        node.copy(this);
        return node;
      };
      TensorNode.prototype.refCopy = function (other) {
        Node.prototype.copy.call(this, other);
        this.x = other.x.refClone();
        this.dx = other.dx.refClone();
      };
      TensorNode.prototype.refClone = function () {
        var node = Object.create(TensorNode.prototype);
        node.refCopy(this);
        return node;
      };
      TensorNode.prototype.backprop = function () {
        this.dx.fill(1);
        this.computeOutDegree();
        this.backpropRec();
      };
      TensorNode.prototype.zeroDerivativesImpl = function () {
        this.dx.zero();
      };

      module.exports = {
        Node: Node,
        ScalarNode: ScalarNode,
        TensorNode: TensorNode
      };
    }, { "../tensor.js": 18 }], 6: [function (require, module, exports) {
      'use strict';

      var utils = require('../utils.js');
      var graph = require('./graph.js');
      var Tensor = require('../tensor.js');

      var Node = graph.Node;
      var ScalarNode = graph.ScalarNode;
      var TensorNode = graph.TensorNode;

      var emptylist = [];

      function liftScalar(x, name) {
        return new ScalarNode(x, emptylist, emptylist, undefined, name);
      };
      function liftTensor(x, name) {
        return new TensorNode(x, emptylist, emptylist, undefined, name);
      };
      function doLift(x, name) {
        return x instanceof Tensor ? liftTensor(x, name) : liftScalar(x, name);
      }

      var ad = {
        lift: function lift(x, name) {
          return x instanceof Node ? x : doLift(x, name);
        },
        isLifted: function isLifted(x) {
          return x instanceof Node;
        },
        value: function value(x) {
          return x instanceof Node ? x.x : x;
        },
        derivative: function derivative(x) {
          return x.dx;
        }
      };

      // Create randomly-initialized params
      // TODO: Use orthogonal initialization?
      ad.params = function (dims, name) {
        return ad.lift(new Tensor(dims).fillRandom(), name);
      };

      var func = require('./func.js');
      var functions = require('./functions.js');
      ad = utils.mergeObjects(ad, func, functions);

      module.exports = ad;
    }, { "../tensor.js": 18, "../utils.js": 19, "./func.js": 3, "./functions.js": 4, "./graph.js": 5 }], 7: [function (require, module, exports) {
      'use strict';

      var assert = require('assert');
      var utils = require('../utils.js');
      var Network = require('./network.js');

      // A computation involving neural nets can be encapsulated inside a larger
      //    neural net. This is essentially function abstraction.
      // NOTE: Neural nets created this way can only be serialized if 'optname'
      //    is provided. Any code attempting to deserialize such a network must
      //    first create an instance of one in order to register the deserializer. 
      function compound(fn, subnets, optname) {
        function CompoundNetwork(subnets) {
          Network.call(this);
          this.name = optname || 'compoundNetwork';
          this.networks = subnets.slice();
          for (var i = 0; i < subnets.length; i++) {
            this.paramGetters = this.paramGetters.concat(subnets[i].paramGetters);
            this.paramSetters = this.paramSetters.concat(subnets[i].paramSetters);
          }
          // In case this network uses any subnetworks more than once
          this.paramGetters = utils.deduplicate(this.paramGetters);
          this.paramSetters = utils.deduplicate(this.paramSetters);
        }
        CompoundNetwork.prototype = Object.create(Network.prototype);
        CompoundNetwork.prototype.eval = fn;
        CompoundNetwork.prototype.setTraining = function (flag) {
          Network.prototype.setTraining.call(this, flag);
          for (var i = 0; i < this.networks.length; i++) {
            this.networks[i].setTraining(flag);
          }
        };
        if (optname) {
          CompoundNetwork.prototype.serializeJSON = function () {
            return {
              type: optname,
              networks: this.networks.map(function (n) {
                return n.serializeJSON();
              })
            };
          };
          Network.deserializers[optname] = function (json) {
            return new CompoundNetwork(json.networks.map(function (jn) {
              return Network.deserializeJSON(jn);
            }));
          };
        } else {
          CompoundNetwork.prototype.serializeJSON = function () {
            assert(false, 'Cannot serialize unnamed compound network.');
          };
        }
        return new CompoundNetwork(subnets);
      }

      // ----------------------------------------------------------------------------


      // What follows in this module is basically a little DSL for defining
      //    compound functions involving neural nets, by manually constructing the
      //    AST for the function. Since our neural nets are (for the time being, at
      //    least) just dataflow graphs, the only operator in this language is
      //    function composition.
      // nn.ast.input() creates an function input AST node.
      // Network.compose() creates a function composition AST node.
      // nn.ast.compile(inputs, outputs) compiles the AST into a neural network that
      //    executes the computation in static single assignment (SSA) form.


      function ASTNode(type, parents) {
        this.type = type;
        this.parents = parents || [];
      }

      // When we have a multi-output network (i.e. Array-of-tensors of output)
      //    and we want a separate AST node for each outputs
      function SelectNetwork(i) {
        Network.call(this);
        this.name = 'select';
        this.i = i;
      }
      SelectNetwork.prototype = Object.create(Network.prototype);
      SelectNetwork.prototype.eval = function (tensors) {
        return tensors[this.i];
      };
      SelectNetwork.prototype.serializeJSON = function () {
        return {
          type: 'select',
          i: this.i
        };
      };
      Network.deserializers.select = function (json) {
        return new SelectNetwork(json.i);
      };
      ASTNode.prototype.split = function (n) {
        var nodes = new Array(n);
        for (var i = 0; i < n; i++) {
          var net = new SelectNetwork(i);
          nodes[i] = net.compose(this);
        }
        return nodes;
      };

      function input() {
        return new ASTNode('input');
      }

      Network.prototype.compose = function () {
        var node = new ASTNode('compose', Array.prototype.slice.call(arguments));
        node.network = this;
        return node;
      };

      // Actually compiling the AST
      function compile(inputs, outputs, optname, optDebug) {
        for (var i = 0; i < inputs.length; i++) {
          assert(inputs[i].type === 'input', 'Inputs to composite neural network must be nn.ast.input()');
        }

        // Topological sort
        var visited = [];
        for (var i = 0; i < outputs.length; i++) {
          var fringe = [outputs[i]];
          while (fringe.length > 0) {
            var node = fringe.pop();
            if (!(node.type === 'input') && visited.indexOf(node) === -1) {
              visited.push(node);
              for (var i = 0; i < node.parents.length; i++) {
                fringe.push(node.parents[i]);
              }
            }
          }
        }
        visited.reverse();

        // Generate SSA code
        var body = 'var args = arguments;\n';
        var outs = [];
        for (var i = 0; i < visited.length; i++) {
          var node = visited[i];
          var ins = node.parents.map(function (p) {
            var i = inputs.indexOf(p);
            if (i !== -1) return 'args[' + i + ']';
            i = visited.indexOf(p);
            if (i !== -1) return 'r' + i;
            assert(false, 'impossible');
          });
          body += 'var r' + i + ' = this.networks[' + i + '].eval(' + ins + ');\n';
          // Optionally, catch NaNs and Infinities at each intermediate network
          if (optDebug) {
            var ri = 'r' + i;
            var ri_val = ri + '_val';
            var neti = 'this.networks[' + i + ']';
            body += ['var ' + ri_val + ' = ' + ri + '.x || ' + ri + ';', 'if (!' + ri_val + '.isFinite().allreduce()) {', '	var err = "Non-finite value in output of network ' + i + ' ("+' + neti + '.name+")\\n";', '   err += "Output:\\n";', '	err += "["+' + ri_val + '.toString()+"]\\n";', '   err += "Inputs:\\n";', ins.map(function (input) {
              var inval = '(' + input + '.x || ' + input + ')';
              return '	err += "["+' + inval + '.toString()+"]\\n";';
            }).join('\n'), '   throw new Error(err);', '}'].join('\n');
          }
          if (outputs.indexOf(node) !== -1) {
            outs.push('r' + i);
          }
        }
        body += 'return ' + (outs.length > 1 ? '[' + outs + ']' : outs[0]) + ';';

        // Create compound network from compiled function
        var fn = new Function(body);
        var networks = visited.map(function (n) {
          return n.network;
        });
        var net = compound(fn, networks);
        net.name = optname || 'compiledNetwork';
        net.nodes = inputs.concat(visited);
        net.inputs = inputs.map(function (n) {
          return net.nodes.indexOf(n);
        });
        net.outputs = outputs.map(function (n) {
          return net.nodes.indexOf(n);
        });

        net.serializeJSON = function () {
          var jnodes = this.nodes.map(function (n) {
            var jn = {
              type: n.type,
              parents: n.parents.map(function (p) {
                return this.nodes.indexOf(p);
              }.bind(this))
            };
            if (jn.type === 'compose') {
              jn.network = n.network.serializeJSON();
            }
            return jn;
          }.bind(this));
          return {
            type: 'compiled',
            name: this.name,
            nodes: jnodes,
            inputs: this.inputs,
            outputs: this.outputs
          };
        };

        return net;
      }
      Network.deserializers.compiled = function (json) {
        var nodes = [];
        for (var i = 0; i < json.nodes.length; i++) {
          var jn = json.nodes[i];
          var n = new ASTNode(jn.type, jn.parents.map(function (pi) {
            return nodes[pi];
          }));
          if (jn.type === 'compose') {
            n.network = Network.deserializeJSON(jn.network);
          }
          nodes.push(n);
        }
        var inputs = json.inputs.map(function (i) {
          return nodes[i];
        });
        var outputs = json.outputs.map(function (i) {
          return nodes[i];
        });
        return compile(inputs, outputs, json.name);
      };

      // ----------------------------------------------------------------------------


      // A common composition pattern is a sequence of 1-to-1 networks
      function sequence(networks, optname, optDebug) {
        var inputNode = input();
        var currNode = inputNode;
        for (var i = 0; i < networks.length; i++) {
          currNode = networks[i].compose(currNode);
        }
        var net = compile([inputNode], [currNode], undefined, optDebug);
        net.name = optname || 'sequenceNetwork';
        // Could use compile's serialization, but there's a more concise option
        net.serializeJSON = function () {
          return {
            type: 'sequence',
            name: this.name,
            networks: this.networks.map(function (n) {
              return n.serializeJSON();
            })
          };
        };
        return net;
      }
      Network.deserializers.sequence = function (json) {
        var networks = json.networks.map(function (jn) {
          return Network.deserializeJSON(jn);
        });
        return sequence(networks, json.name);
      };

      // ----------------------------------------------------------------------------


      module.exports = {
        compound: compound,
        ast: {
          input: input,
          compile: compile
        },
        sequence: sequence
      };
    }, { "../utils.js": 19, "./network.js": 10, "assert": 20 }], 8: [function (require, module, exports) {
      'use strict';

      var utils = require('../utils.js');
      var Network = require('./network.js');

      module.exports = {
        Network: Network,
        deserializeJSON: Network.deserializeJSON
      };

      // Utilities
      var lifting = require('./lifting.js');
      var composition = require('./composition.js');

      // Networks
      var lifted = require('./networks/lifted.js');
      var linear = require('./networks/linear.js');
      var convolution = require('./networks/convolution.js');
      var pooling = require('./networks/pooling.js');
      var activation = require('./networks/activation.js');
      var perceptron = require('./networks/perceptron.js');
      var misc = require('./networks/misc.js');

      module.exports = utils.mergeObjects(module.exports, lifting, composition, lifted, linear, convolution, pooling, activation, perceptron, misc);
    }, { "../utils.js": 19, "./composition.js": 7, "./lifting.js": 9, "./network.js": 10, "./networks/activation.js": 11, "./networks/convolution.js": 12, "./networks/lifted.js": 13, "./networks/linear.js": 14, "./networks/misc.js": 15, "./networks/perceptron.js": 16, "./networks/pooling.js": 17 }], 9: [function (require, module, exports) {
      'use strict';

      var Network = require('./network.js');

      // Any Tensor-valued AD function can be turned into a neural network with no
      //    parameters
      function lift(adfn, optname) {
        var net = new Network();
        net.eval = adfn;
        net.name = optname || 'liftedNetwork';
        if (optname) {
          net.serializeJSON = function () {
            return { type: optname };
          };
          Network.deserializers[optname] = function (json) {
            return net;
          };
        } else {
          net.serializeJSON = function () {
            assert(false, 'Cannot serialize unnamed lifted network.');
          };
        }
        return net;
      }

      // If 'adfn' takes some number of tensor arguments followed by some number of
      //    other (parameter-like) arguments, then 'partialeval' returns a Network
      //    which is partially-evaluated on those parameter arguments: its 'eval'
      //    function takes in just the tensor arguments.
      // This is especially useful for turning multi-arg AD functions into
      //    parameterized, single-arg networks that can be stacked in sequence.
      function partialeval(adfn, name) {
        // Make a partially-evaluated AD function, then lift that
        // Have to provide a custom serializer which records the partially-
        //    evaluated arguments.
        var netCreateFn = function netCreateFn() {
          var partialargs = Array.prototype.slice.call(arguments);
          var fnToLift = function fnToLift(t) {
            var tensorargs = Array.prototype.slice.call(arguments);
            return adfn.apply(null, tensorargs.concat(partialargs));
          };
          var net = lift(fnToLift);
          net.name = name;
          if (name) {
            net.serializeJSON = function () {
              var json = {
                type: name
              };
              for (var i = 0; i < partialargs.length; i++) {
                json['arg' + i] = partialargs[i];
              }
              return json;
            };
          }
          return net;
        };

        if (name) {
          Network.deserializers[name] = function (json) {
            var args = [];
            for (var prop in json) {
              if (prop.startsWith('arg')) {
                var idx = parseInt(prop.slice(3));
                args[idx] = json[prop];
              }
            }
            return netCreateFn.apply(null, args);
          };
        }

        return netCreateFn;
      }

      module.exports = {
        lift: lift,
        partialeval: partialeval
      };
    }, { "./network.js": 10 }], 10: [function (require, module, exports) {
      'use strict';

      var assert = require('assert');

      // Base class for all neural networks
      function Network() {
        this.name = '';
        this.isTraining = false;
        // These arrays store functions which get/set the parameters of the
        //    network (as AD nodes)
        this.paramGetters = [];
        this.paramSetters = [];
      }

      // Evaluate the function represented by this neural network
      Network.prototype.eval = function () {
        assert(false, "Neural networks must implement the 'eval' method.");
      };

      // Get the parameters of this network
      Network.prototype.getParameters = function () {
        // Cache the results
        if (this.__parameters === undefined) {
          this.__parameters = this.paramGetters.map(function (f) {
            return f();
          });
        }
        return this.__parameters;
      };

      // Set the parameters of this network
      Network.prototype.setParameters = function (params) {
        if (params.length !== this.paramSetters.length) {
          assert(false, 'Network.setParameters: size mismatch (network has ' + this.paramSetters.length + ' parameters, not ' + params.length);
        }
        for (var i = 0; i < params.length; i++) {
          this.paramSetters[i](params[i]);
        }
        // Replace the cached parameters with the new ones
        this.__parameters = params.slice();
      };

      // Set whether the network is training or not (this controls whether
      //    derivatives will backpropagate through the parameters).
      Network.prototype.setTraining = function (boolflag) {
        this.isTraining = boolflag;
      };

      // Networks can be serialized and deserialized via JSON
      Network.prototype.serializeJSON = function () {
        assert(false, "Neural networks must implement the 'serializeJSON' method.");
      };
      Network.deserializers = {};
      Network.deserializeJSON = function (json) {
        assert(json.type !== undefined, "Network JSON blob has no 'type' field.");
        assert(Network.deserializers.hasOwnProperty(json.type), "Network JSON blob has unrecognized type '" + json.type + "'");
        return Network.deserializers[json.type](json);
      };

      module.exports = Network;
    }, { "assert": 20 }], 11: [function (require, module, exports) {
      'use strict';

      var Tensor = require('../../tensor.js');
      var ad = require('../../ad');
      var lift = require('../lifting.js').lift;

      // The 'lifted' module already defines sigmoid and tanh.


      var relu = lift(ad.newUnaryFunction({
        OutputType: Tensor,
        name: 'relu',
        forward: function forward(x) {
          x = ad.value(x);
          var y = x.clone();
          var n = x.length;
          while (n--) {
            y.data[n] = y.data[n] < 0 ? 0 : y.data[n];
          }
          return y;
        },
        backward: function backward(x) {
          var n = x.x.length;
          while (n--) {
            x.dx.data[n] += x.x.data[n] <= 0 ? 0 : this.dx.data[n];
          }
        }
      }), 'relu');

      // Sigmoid, shifted and scaled to the range (-1, 1)
      // Same output range as tanh, but numerically stable (i.e. doesn't give NaNs
      //    for large inputs).
      var sigmoidCentered = lift(function (x) {
        return ad.tensor.sub(ad.tensor.mul(ad.tensor.sigmoid(x), 2), 1);
      });

      module.exports = {
        relu: relu,
        sigmoidCentered: sigmoidCentered
      };
    }, { "../../ad": 6, "../../tensor.js": 18, "../lifting.js": 9 }], 12: [function (require, module, exports) {
      'use strict';

      var Tensor = require('../../tensor.js');
      var ad = require('../../ad');
      var Network = require('../network.js');
      var assert = require('assert');

      // Adapted from:
      // https://github.com/karpathy/convnetjs/blob/master/src/
      //    convnet_layers_dotproducts.js


      // Convolutions operate on rank-3 tensors.
      // The dimensions of the tensor correspond to image dimensions as:
      //    - dims[0]: depth/channel
      //    - dims[1]: height
      //    - dims[2]: width
      // So essentially, images are stored as separate spatial slices for each
      //    channel. This is not how convnetjs does it, but it appears to be
      //    consistent with torch.

      function ConvolutionNetwork(nIn, nOut, fW, fH, sX, sY, pX, pY, optname) {
        Network.call(this);
        this.name = optname || 'convolution';
        this.inDepth = nIn;
        this.outDepth = nOut;
        this.filterWidth = fW;
        this.filterHeight = fH;
        this.strideX = sX;
        this.strideY = sY;
        this.padX = pX;
        this.padY = pY;

        this.filters = ad.params([nOut, nIn, fH, fW], this.name + '_filters');
        this.biases = ad.params([nOut], this.name + '_biases');
        this.paramGetters = [function () {
          return this.filters;
        }.bind(this), function () {
          return this.biases;
        }.bind(this)];
        this.paramSetters = [function (filters) {
          this.filters = filters;
        }.bind(this), function (biases) {
          this.biases = biases;
        }.bind(this)];
      }
      ConvolutionNetwork.prototype = Object.create(Network.prototype);

      ConvolutionNetwork.prototype.serializeJSON = function () {
        return {
          type: 'convolution',
          name: this.name,
          inDepth: this.inDepth,
          outDepth: this.outDepth,
          filterWidth: this.filterWidth,
          filterHeight: this.filterHeight,
          strideX: this.strideX,
          strideY: this.strideY,
          padX: this.padX,
          padY: this.padY,
          filters: ad.value(this.filters).toFlatArray(),
          biases: ad.value(this.biases).toFlatArray()
        };
      };
      Network.deserializers.convolution = function (json) {
        var net = new ConvolutionNetwork(json.inDepth, json.outDepth, json.filterWidth, json.filterHeight, json.strideX, json.strideY, json.padX, json.padY, json.name);
        ad.value(net.filters).fromFlatArray(json.filters);
        ad.value(net.biases).fromFlatArray(json.biases);
        return net;
      };

      var convolve = ad.newFunction({
        OutputType: Tensor,
        name: 'convolution',
        forward: function forward(inImg, filters, biases, strideX, strideY, padX, padY) {

          inImg = ad.value(inImg);
          filters = ad.value(filters);
          biases = ad.value(biases);

          var fH = filters.dims[2];
          var fW = filters.dims[3];
          var iD = inImg.dims[0];
          var iH = inImg.dims[1];
          var iW = inImg.dims[2];
          var oD = filters.dims[0];

          var oH = Math.floor((iH + 2 * padY - fH) / strideY + 1);
          var oW = Math.floor((iW + 2 * padX - fW) / strideX + 1);

          //console.log(oD, " ", oH, " ", oW);


          if (iD !== filters.dims[1]) {
            assert(false, 'Convolutional network: input depth is ' + iD + ' but should be ' + filters.dims[1]);
          }

          var outImg = new Tensor([oD, oH, oW]);

          for (var d = 0; d < oD; d++) {
            var x = -padX;
            var y = -padY;
            for (var ay = 0; ay < oH; y += strideY, ay++) {
              x = -padX;
              for (var ax = 0; ax < oW; x += strideX, ax++) {
                // Convolution
                var a = biases.data[d];
                for (var fd = 0; fd < iD; fd++) {
                  for (var fy = 0; fy < fH; fy++) {
                    var iy = y + fy;
                    for (var fx = 0; fx < fW; fx++) {
                      var ix = x + fx;
                      if (iy >= 0 && iy < iH && ix >= 0 && ix < iW) {
                        var iIdx = ix + iW * (iy + iH * fd);
                        var fIdx = fx + fW * (fy + fH * (fd + iD * d));
                        a += filters.data[fIdx] * inImg.data[iIdx];
                      }
                    }
                  }
                }
                // Set ouput pixel
                outImg.data[ax + oW * (ay + oH * d)] = a;
              }
            }
          }

          return outImg;
        },
        backward: function backward(inImg, filters, biases, strideX, strideY, padX, padY) {
          var inImgP = ad.value(inImg);
          var filtersP = ad.value(filters);
          var biasesP = ad.value(biases);
          var iIs = inImg !== inImgP;
          var fIs = filters !== filtersP;
          var bIs = biases !== biasesP;

          var fH = filtersP.dims[2];
          var fW = filtersP.dims[3];
          var iD = inImgP.dims[0];
          var iH = inImgP.dims[1];
          var iW = inImgP.dims[2];
          var oD = filtersP.dims[0];
          var oH = this.x.dims[1];
          var oW = this.x.dims[2];

          for (var d = 0; d < oD; d++) {
            var x = -padX;
            var y = -padY;
            for (var ay = 0; ay < oH; y += strideY, ay++) {
              x = -padX;
              for (var ax = 0; ax < oW; x += strideX, ax++) {
                var thisGrad = this.dx.data[ax + oW * (ay + oH * d)];
                // Convolution
                if (bIs) biases.dx.data[d] += thisGrad;
                for (var fd = 0; fd < iD; fd++) {
                  for (var fy = 0; fy < fH; fy++) {
                    var iy = y + fy;
                    for (var fx = 0; fx < fW; fx++) {
                      var ix = x + fx;
                      if (iy >= 0 && iy < iH && ix >= 0 && ix < iW) {
                        var iIdx = ix + iW * (iy + iH * fd);
                        var fIdx = fx + fW * (fy + fH * (fd + iD * d));
                        if (iIs) {
                          inImg.dx.data[iIdx] += filtersP.data[fIdx] * thisGrad;
                        }
                        if (fIs) {
                          filters.dx.data[fIdx] += inImgP.data[iIdx] * thisGrad;
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        },
        getParents: function getParents(inImg, filters, biases, strideX, strideY, padX, padY) {
          var p = [];
          if (ad.isLifted(inImg)) p.push(inImg);
          if (ad.isLifted(filters)) p.push(filters);
          if (ad.isLifted(biases)) p.push(biases);
          return p;
        }
      });

      ConvolutionNetwork.prototype.eval = function (img) {
        var filters = this.isTraining ? this.filters : ad.value(this.filters);
        var biases = this.isTraining ? this.biases : ad.value(this.biases);
        return convolve(img, filters, biases, this.strideX, this.strideY, this.padX, this.padY);
      };

      function convolution(opts, optname) {
        var nIn = opts.inDepth || 1;
        var nOut = opts.outDepth || 1;
        var fW = opts.filterWidth || opts.filterSize;
        var fH = opts.filterHeight || opts.filterSize;
        var sX = opts.strideX || opts.stride || 1;
        var sY = opts.strideY || opts.stride || 1;
        var pX = opts.padX || opts.pad || 'same';
        var pY = opts.padY || opts.pad || 'same';
        // Can specify that output should be padded to be the same size as the input
        //    (assuming a stride of 1)
        if (pX === 'same') {
          pX = Math.floor((fW - 1) / 2);
        }
        if (pY === 'same') {
          pY = Math.floor((fH - 1) / 2);
        }
        return new ConvolutionNetwork(nIn, nOut, fW, fH, sX, sY, pX, pY, optname);
      };

      module.exports = {
        convolution: convolution,
        convolve: convolve
      };
    }, { "../../ad": 6, "../../tensor.js": 18, "../network.js": 10, "assert": 20 }], 13: [function (require, module, exports) {
      'use strict';

      var adfunctions = require('../../ad/functions.js');
      var lifting = require('../lifting.js');

      // We go ahead and lift all of the Tensor-valued AD functions in
      //    ad/functions.js
      module.exports = {};
      for (var fnname in adfunctions.tensor) {
        module.exports[fnname] = lifting.lift(adfunctions.tensor[fnname], fnname);
      }

      // A few of these functions make more sense when partially-evaluated
      module.exports.range = lifting.partialeval(adfunctions.tensor.range, 'range');
      module.exports.split = lifting.partialeval(adfunctions.tensor.split, 'split');
      module.exports.reshape = lifting.partialeval(adfunctions.tensor.reshape, 'reshape');
    }, { "../../ad/functions.js": 4, "../lifting.js": 9 }], 14: [function (require, module, exports) {
      'use strict';

      var Tensor = require('../../tensor.js');
      var ad = require('../../ad');
      var Network = require('../network.js');
      var assert = require('assert');

      // Fully connected network
      function LinearNetwork(nIn, nOut, optname) {
        Network.call(this);
        this.name = optname || 'linear';
        this.inSize = nIn;
        this.outSize = nOut;

        this.weights = ad.params([nOut, nIn], this.name + '_weights');
        this.biases = ad.params([nOut], this.name + '_biases');
        this.paramGetters = [function () {
          return this.weights;
        }.bind(this), function () {
          return this.biases;
        }.bind(this)];
        this.paramSetters = [function (weights) {
          this.weights = weights;
        }.bind(this), function (biases) {
          this.biases = biases;
        }.bind(this)];
      }
      LinearNetwork.prototype = Object.create(Network.prototype);

      LinearNetwork.prototype.serializeJSON = function () {
        return {
          type: 'linear',
          name: this.name,
          inSize: this.inSize,
          outSize: this.outSize,
          weights: ad.value(this.weights).toFlatArray(),
          biases: ad.value(this.biases).toFlatArray()
        };
      };
      Network.deserializers.linear = function (json) {
        var net = new LinearNetwork(json.inSize, json.outSize, json.name);
        ad.value(net.weights).fromFlatArray(json.weights);
        ad.value(net.biases).fromFlatArray(json.biases);
        return net;
      };

      var mvmuladd = ad.newFunction({
        OutputType: Tensor,
        name: 'mvmuladd',
        forward: function forward(A, x, b) {
          A = ad.value(A);
          x = ad.value(x);
          b = ad.value(b);
          var w = x.length;
          var h = b.length;
          if (w !== A.dims[1]) {
            assert(false, 'Linear network: input size is ' + w + ' but should be ' + A.dims[1]);
          }
          var y = b.clone();
          for (var r = 0; r < h; r++) {
            var off = r * w;
            for (var c = 0; c < w; c++) {
              y.data[r] += A.data[off + c] * x.data[c];
            }
          }
          return y;
        },
        backward: function backward(A, x, b) {
          var Ap = ad.value(A);
          var xp = ad.value(x);
          var bp = ad.value(b);
          var aIs = A !== Ap;
          var xIs = x !== xp;
          var bIs = b !== bp;
          var w = xp.length;
          var h = bp.length;
          for (var r = 0; r < h; r++) {
            var off = r * w;
            var thisdx = this.dx.data[r];
            if (bIs) {
              b.dx.data[r] += thisdx;
            }
            for (var c = 0; c < w; c++) {
              if (xIs) {
                x.dx.data[c] += Ap.data[off + c] * thisdx;
              }
              if (aIs) {
                A.dx.data[off + c] += xp.data[c] * thisdx;
              }
            }
          }
        },
        getParents: ad.naryGetParents
      });

      LinearNetwork.prototype.eval = function (x) {
        var A = this.isTraining ? this.weights : ad.value(this.weights);
        var b = this.isTraining ? this.biases : ad.value(this.biases);
        return mvmuladd(A, x, b);
      };

      function linear(nIn, nOut, optname) {
        return new LinearNetwork(nIn, nOut, optname);
      }

      // ----------------------------------------------------------------------------


      // Fully connected network between the layers (i.e. channels) of an image at 
      //    each pixel
      function LayerwiseLinearNetwork(nIn, nOut, optname) {
        Network.call(this);
        this.name = optname || 'layerwiseLinear';
        this.inSize = nIn;
        this.outSize = nOut;

        this.weights = ad.params([nOut, nIn], this.name + '_weights');
        this.biases = ad.params([nOut], this.name + '_biases');
        this.paramGetters = [function () {
          return this.weights;
        }.bind(this), function () {
          return this.biases;
        }.bind(this)];
        this.paramSetters = [function (weights) {
          this.weights = weights;
        }.bind(this), function (biases) {
          this.biases = biases;
        }.bind(this)];
      }
      LayerwiseLinearNetwork.prototype = Object.create(Network.prototype);

      LayerwiseLinearNetwork.prototype.serializeJSON = function () {
        return {
          type: 'layerwiseLinear',
          name: this.name,
          inSize: this.inSize,
          outSize: this.outSize,
          weights: ad.value(this.weights).toFlatArray(),
          biases: ad.value(this.biases).toFlatArray()
        };
      };
      Network.deserializers.layerwiseLinear = function (json) {
        var net = new LayerwiseLinearNetwork(json.inSize, json.outSize, json.name);
        ad.value(net.weights).fromFlatArray(json.weights);
        ad.value(net.biases).fromFlatArray(json.biases);
        return net;
      };

      var layerwiseMVMulAdd = ad.newFunction({
        OutputType: Tensor,
        name: 'layerwiseMVMulAdd',
        forward: function forward(img, weights, biases) {
          img = ad.value(img);
          weights = ad.value(weights);
          biases = ad.value(biases);
          var inD = img.dims[0];
          if (inD !== weights.dims[1]) {
            assert(false, 'LayerwiseLinear Network: input depth is ' + inD + ' but should be ' + weights.dims[1]);
          }
          var h = img.dims[1];
          var w = img.dims[2];
          var outD = weights.dims[0];

          var outImg = new Tensor([outD, h, w]);

          for (var y = 0; y < h; y++) {
            for (var x = 0; x < w; x++) {
              for (var od = 0; od < outD; od++) {
                var outIdx = x + w * (y + h * od);
                outImg.data[outIdx] = biases.data[od];
                for (var id = 0; id < inD; id++) {
                  var wIdx = id + od * inD;
                  var wt = weights.data[wIdx];
                  var inIdx = x + w * (y + h * id);
                  var imval = img.data[inIdx];
                  outImg.data[outIdx] += wt * imval;
                }
              }
            }
          }

          return outImg;
        },
        backward: function backward(img, weights, biases) {
          var imgp = ad.value(img);
          var weightsp = ad.value(weights);
          var biasesp = ad.value(biases);
          var imgIs = img !== imgp;
          var weightsIs = weights !== weightsp;
          var biasesIs = biases !== biasesp;
          var h = imgp.dims[1];
          var w = imgp.dims[2];
          var outD = weightsp.dims[0];
          var inD = weightsp.dims[1];

          for (var y = 0; y < h; y++) {
            for (var x = 0; x < w; x++) {
              for (var od = 0; od < outD; od++) {
                var outIdx = x + w * (y + h * od);
                var thisdx = this.dx.data[outIdx];
                if (biasesIs) {
                  biases.dx.data[od] += thisdx;
                }
                for (var id = 0; id < inD; id++) {
                  var wIdx = id + od * inD;
                  var inIdx = x + w * (y + h * id);
                  if (weightsIs) {
                    var imval = imgp.data[inIdx];
                    weights.dx.data[wIdx] += imval * thisdx;
                  }
                  if (imgIs) {
                    var wt = weightsp.data[wIdx];
                    img.dx.data[inIdx] += wt * thisdx;
                  }
                }
              }
            }
          }
        },
        getParents: ad.naryGetParents
      });

      LayerwiseLinearNetwork.prototype.eval = function (img) {
        var weights = this.isTraining ? this.weights : ad.value(this.weights);
        var biases = this.isTraining ? this.biases : ad.value(this.biases);
        return layerwiseMVMulAdd(img, weights, biases);
      };

      function layerwiseLinear(nIn, nOut, optname) {
        return new LayerwiseLinearNetwork(nIn, nOut, optname);
      }

      // ----------------------------------------------------------------------------


      module.exports = {
        linear: linear,
        layerwiseLinear: layerwiseLinear
      };
    }, { "../../ad": 6, "../../tensor.js": 18, "../network.js": 10, "assert": 20 }], 15: [function (require, module, exports) {
      'use strict';

      var ad = require('../../ad');
      var Network = require('../network.js');

      // Network that takes no inputs and returns a constant set of parameters
      function ConstantParamNetwork(dims, optname) {
        Network.call(this);
        this.name = optname || 'constantparams';
        this.dims = dims;

        this.params = ad.params(dims, this.name);
        this.paramGetters = [function () {
          return this.params;
        }.bind(this)];
        this.paramSetters = [function (params) {
          this.params = params;
        }.bind(this)];
      };
      ConstantParamNetwork.prototype = Object.create(Network.prototype);
      ConstantParamNetwork.prototype.eval = function () {
        return this.isTraining ? this.params : ad.value(this.params);
      };
      ConstantParamNetwork.prototype.serializeJSON = function () {
        return {
          type: 'constantparams',
          name: this.name,
          dims: this.dims,
          params: ad.value(this.params).toFlatArray()
        };
      };
      Network.deserializers.constantparams = function (json) {
        var net = new ConstantParamNetwork(json.dims, json.name);
        ad.value(net.params).fromFlatArray(json.params);
        return net;
      };
      function constantparams(dims, optname) {
        return new ConstantParamNetwork(dims, optname);
      }

      module.exports = {
        constantparams: constantparams
      };
    }, { "../../ad": 6, "../network.js": 10 }], 16: [function (require, module, exports) {
      'use strict';

      var sequence = require('../composition.js').sequence;
      var linear = require('./linear.js').linear;

      // Convenience function for defining multilayer perceptrons
      function mlp(nIn, layerdefs, optname, optDebug) {
        optname = optname || 'mlp';
        var nets = [];
        for (var i = 0; i < layerdefs.length; i++) {
          var ldef = layerdefs[i];
          nets.push(linear(nIn, ldef.nOut, optname + '_layer' + i));
          if (ldef.activation) {
            nets.push(ldef.activation);
          }
          nIn = ldef.nOut;
        }
        return sequence(nets, optname || 'multiLayerPerceptron', optDebug);
      }

      module.exports = {
        mlp: mlp
      };
    }, { "../composition.js": 7, "./linear.js": 14 }], 17: [function (require, module, exports) {
      'use strict';

      var Tensor = require('../../tensor.js');
      var ad = require('../../ad');
      var Network = require('../network.js');

      // Images are represented as in convolution.js


      // Max pooling ----------------------------------------------------------------

      function MaxPoolNetwork(fW, fH, sX, sY, pX, pY) {
        Network.call(this);
        this.filterWidth = fW;
        this.filterHeight = fH;
        this.strideX = sX;
        this.strideY = sY;
        this.padX = pX;
        this.padY = pY;
        this.name = 'maxpool';
      }
      MaxPoolNetwork.prototype = Object.create(Network.prototype);

      MaxPoolNetwork.prototype.serializeJSON = function () {
        return {
          type: 'maxpool',
          filterWidth: this.filterWidth,
          filterHeight: this.filterHeight,
          strideX: this.strideX,
          strideY: this.strideY,
          padX: this.padX,
          padY: this.padY
        };
      };
      Network.deserializers.maxpool = function (json) {
        return new MaxPoolNetwork(json.filterWidth, json.filterHeight, json.strideX, json.strideY, json.padX, json.padY);
      };

      // Adapted from:
      // https://github.com/karpathy/convnetjs/blob/master/src/convnet_layers_pool.js
      // Store the indices of where the maxes came from, for more efficient backprop
      var maxIndices;
      var maxpoolingImpl = ad.newFunction({
        OutputType: Tensor,
        name: 'maxpooling',
        forward: function forward(inImg, fW, fH, sX, sY, pX, pY) {
          inImg = ad.value(inImg);

          var D = inImg.dims[0];
          var iH = inImg.dims[1];
          var iW = inImg.dims[2];
          var oH = Math.floor((iH + 2 * pY - fH) / sY + 1);
          var oW = Math.floor((iW + 2 * pX - fW) / sX + 1);

          var outImg = new Tensor([D, oH, oW]);
          maxIndices = new Int32Array(D * oH * oW);

          for (var d = 0; d < D; d++) {
            var x = -pX;
            var y = -pY;
            for (var ay = 0; ay < oH; y += sY, ay++) {
              x = -pX;
              for (var ax = 0; ax < oW; x += sX, ax++) {
                // Find max within filter window
                var maxval = -Infinity;
                var maxidx = -1;
                for (var fy = 0; fy < fH; fy++) {
                  var iy = y + fy;
                  for (var fx = 0; fx < fW; fx++) {
                    var ix = x + fx;
                    if (iy >= 0 && iy < iH && ix >= 0 && ix < iW) {
                      var idx = ix + iW * (iy + iH * d);
                      var v = inImg.data[idx];
                      if (v > maxval) {
                        maxval = v;
                        maxidx = idx;
                      }
                    }
                  }
                }
                // Set ouput pixel
                var outidx = ax + oW * (ay + oH * d);
                outImg.data[outidx] = maxval;
                maxIndices[outidx] = maxidx;
              }
            }
          }

          return outImg;
        },
        backward: function backward(inImg, fW, fH, sX, sY, pX, pY) {
          // No need for an 'isLifted' check: there's only one possible lifted
          //    argument (inImg), so if we are backprop'ing, it must be lifted.
          var D = inImg.x.dims[0];
          var iH = inImg.x.dims[1];
          var iW = inImg.x.dims[2];
          var oH = this.x.dims[1];
          var oW = this.x.dims[2];

          for (var d = 0; d < D; d++) {
            var x = -pX;
            var y = -pY;
            for (var ay = 0; ay < oH; y += sY, ay++) {
              x = -pX;
              for (var ax = 0; ax < oW; x += sX, ax++) {
                // Accumulate into correct derivative using maxIndices
                var outidx = ax + oW * (ay + oH * d);
                var inidx = this.maxIndices[outidx];
                inImg.dx.data[inidx] += this.dx.data[outidx];
              }
            }
          }
        },
        getParents: function getParents(inImg, fW, fH, sX, sY, pX, pY) {
          return ad.isLifted(inImg) ? [inImg] : [];
        }
      });
      function maxpooling(inImg, fW, fH, sX, sY, pX, pY) {
        var outImg = maxpoolingImpl(inImg, fW, fH, sX, sY, pX, pY);
        if (ad.isLifted(outImg)) {
          outImg.maxIndices = maxIndices;
        }
        return outImg;
      }

      MaxPoolNetwork.prototype.eval = function (img) {
        return maxpooling(img, this.filterWidth, this.filterHeight, this.strideX, this.strideY, this.padX, this.padY);
      };

      function maxpool(opts) {
        var fW = opts.filterWidth || opts.filterSize;
        var fH = opts.filterHeight || opts.filterSize;
        var sX = opts.strideX || opts.stride || fW;
        var sY = opts.strideY || opts.stride || fH;
        var pX = opts.padX || opts.pad || 0;
        var pY = opts.padY || opts.pad || 0;
        return new MaxPoolNetwork(fW, fH, sX, sY, pX, pY);
      }

      // Min pooling ----------------------------------------------------------------

      function MinPoolNetwork(fW, fH, sX, sY, pX, pY) {
        Network.call(this);
        this.filterWidth = fW;
        this.filterHeight = fH;
        this.strideX = sX;
        this.strideY = sY;
        this.padX = pX;
        this.padY = pY;
        this.name = 'minpool';
      }
      MinPoolNetwork.prototype = Object.create(Network.prototype);

      MinPoolNetwork.prototype.serializeJSON = function () {
        return {
          type: 'minpool',
          filterWidth: this.filterWidth,
          filterHeight: this.filterHeight,
          strideX: this.strideX,
          strideY: this.strideY,
          padX: this.padX,
          padY: this.padY
        };
      };
      Network.deserializers.minpool = function (json) {
        return new MinPoolNetwork(json.filterWidth, json.filterHeight, json.strideX, json.strideY, json.padX, json.padY);
      };

      var minIndices;
      var minpoolingImpl = ad.newFunction({
        OutputType: Tensor,
        name: 'maxpooling',
        forward: function forward(inImg, fW, fH, sX, sY, pX, pY) {
          inImg = ad.value(inImg);

          var D = inImg.dims[0];
          var iH = inImg.dims[1];
          var iW = inImg.dims[2];
          var oH = Math.floor((iH + 2 * pY - fH) / sY + 1);
          var oW = Math.floor((iW + 2 * pX - fW) / sX + 1);

          var outImg = new Tensor([D, oH, oW]);
          minIndices = new Int32Array(D * oH * oW);

          for (var d = 0; d < D; d++) {
            var x = -pX;
            var y = -pY;
            for (var ay = 0; ay < oH; y += sY, ay++) {
              x = -pX;
              for (var ax = 0; ax < oW; x += sX, ax++) {
                // Find min within filter window
                var minval = Infinity;
                var minidx = -1;
                for (var fy = 0; fy < fH; fy++) {
                  var iy = y + fy;
                  for (var fx = 0; fx < fW; fx++) {
                    var ix = x + fx;
                    if (iy >= 0 && iy < iH && ix >= 0 && ix < iW) {
                      var idx = ix + iW * (iy + iH * d);
                      var v = inImg.data[idx];
                      if (v < minval) {
                        minval = v;
                        minidx = idx;
                      }
                    }
                  }
                }
                // Set ouput pixel
                var outidx = ax + oW * (ay + oH * d);
                outImg.data[outidx] = minval;
                minIndices[outidx] = minidx;
              }
            }
          }

          return outImg;
        },
        backward: function backward(inImg, fW, fH, sX, sY, pX, pY) {
          // No need for an 'isLifted' check: there's only one possible lifted
          //    argument (inImg), so if we are backprop'ing, it must be lifted.
          var D = inImg.x.dims[0];
          var iH = inImg.x.dims[1];
          var iW = inImg.x.dims[2];
          var oH = this.x.dims[1];
          var oW = this.x.dims[2];

          for (var d = 0; d < D; d++) {
            var x = -pX;
            var y = -pY;
            for (var ay = 0; ay < oH; y += sY, ay++) {
              x = -pX;
              for (var ax = 0; ax < oW; x += sX, ax++) {
                // Accumulate into correct derivative using minIndices
                var outidx = ax + oW * (ay + oH * d);
                var inidx = this.minIndices[outidx];
                inImg.dx.data[inidx] += this.dx.data[outidx];
              }
            }
          }
        },
        getParents: function getParents(inImg, fW, fH, sX, sY, pX, pY) {
          return ad.isLifted(inImg) ? [inImg] : [];
        }
      });
      function minpooling(inImg, fW, fH, sX, sY, pX, pY) {
        var outImg = minpoolingImpl(inImg, fW, fH, sX, sY, pX, pY);
        if (ad.isLifted(outImg)) {
          outImg.minIndices = minIndices;
        }
        return outImg;
      }

      MinPoolNetwork.prototype.eval = function (img) {
        return minpooling(img, this.filterWidth, this.filterHeight, this.strideX, this.strideY, this.padX, this.padY);
      };

      function minpool(opts) {
        var fW = opts.filterWidth || opts.filterSize;
        var fH = opts.filterHeight || opts.filterSize;
        var sX = opts.strideX || opts.stride || fW;
        var sY = opts.strideY || opts.stride || fH;
        var pX = opts.padX || opts.pad || 0;
        var pY = opts.padY || opts.pad || 0;
        return new MinPoolNetwork(fW, fH, sX, sY, pX, pY);
      }

      // Mean (i.e. average) pooling ------------------------------------------------


      function MeanPoolNetwork(fW, fH, sX, sY, pX, pY) {
        Network.call(this);
        this.filterWidth = fW;
        this.filterHeight = fH;
        this.strideX = sX;
        this.strideY = sY;
        this.padX = pX;
        this.padY = pY;
        this.name = 'meanpool';
      }
      MeanPoolNetwork.prototype = Object.create(Network.prototype);

      MeanPoolNetwork.prototype.serializeJSON = function () {
        return {
          type: 'meanpool',
          filterWidth: this.filterWidth,
          filterHeight: this.filterHeight,
          strideX: this.strideX,
          strideY: this.strideY,
          padX: this.padX,
          padY: this.padY
        };
      };
      Network.deserializers.meanpool = function (json) {
        return new MeanPoolNetwork(json.filterWidth, json.filterHeight, json.strideX, json.strideY, json.padX, json.padY);
      };

      var meanpooling = ad.newFunction({
        OutputType: Tensor,
        name: 'meanpooling',
        forward: function forward(inImg, fW, fH, sX, sY, pX, pY) {
          inImg = ad.value(inImg);

          var D = inImg.dims[0];
          var iH = inImg.dims[1];
          var iW = inImg.dims[2];
          var oH = Math.floor((iH + 2 * pY - fH) / sY + 1);
          var oW = Math.floor((iW + 2 * pX - fW) / sX + 1);
          var fN = fW * fH;

          var outImg = new Tensor([D, oH, oW]);

          for (var d = 0; d < D; d++) {
            var x = -pX;
            var y = -pY;
            for (var ay = 0; ay < oH; y += sY, ay++) {
              x = -pX;
              for (var ax = 0; ax < oW; x += sX, ax++) {
                // Compute average within filter window
                var avgval = 0;
                for (var fy = 0; fy < fH; fy++) {
                  var iy = y + fy;
                  for (var fx = 0; fx < fW; fx++) {
                    var ix = x + fx;
                    if (iy >= 0 && iy < iH && ix >= 0 && ix < iW) {
                      var idx = ix + iW * (iy + iH * d);
                      var v = inImg.data[idx];
                      avgval += v;
                    }
                  }
                }
                // Set ouput pixel
                var outidx = ax + oW * (ay + oH * d);
                outImg.data[outidx] = avgval / fN;
              }
            }
          }

          return outImg;
        },
        backward: function backward(inImg, fW, fH, sX, sY, pX, pY) {
          // No need for an 'isLifted' check: there's only one possible lifted
          //    argument (inImg), so if we are backprop'ing, it must be lifted.
          var D = inImg.x.dims[0];
          var iH = inImg.x.dims[1];
          var iW = inImg.x.dims[2];
          var oH = this.x.dims[1];
          var oW = this.x.dims[2];
          var fN = fW * fH;

          for (var d = 0; d < D; d++) {
            var x = -pX;
            var y = -pY;
            for (var ay = 0; ay < oH; y += sY, ay++) {
              x = -pX;
              for (var ax = 0; ax < oW; x += sX, ax++) {
                var outidx = ax + oW * (ay + oH * d);
                var outDx = this.dx.data[outidx] / fN;
                for (var fy = 0; fy < fH; fy++) {
                  var iy = y + fy;
                  for (var fx = 0; fx < fW; fx++) {
                    var ix = x + fx;
                    if (iy >= 0 && iy < iH && ix >= 0 && ix < iW) {
                      var inidx = ix + iW * (iy + iH * d);
                      inImg.dx.data[inidx] += outDx;
                    }
                  }
                }
              }
            }
          }
        },
        getParents: function getParents(inImg, fW, fH, sX, sY, pX, pY) {
          return ad.isLifted(inImg) ? [inImg] : [];
        }
      });

      MeanPoolNetwork.prototype.eval = function (img) {
        return meanpooling(img, this.filterWidth, this.filterHeight, this.strideX, this.strideY, this.padX, this.padY);
      };

      function meanpool(opts) {
        var fW = opts.filterWidth || opts.filterSize;
        var fH = opts.filterHeight || opts.filterSize;
        var sX = opts.strideX || opts.stride || fW;
        var sY = opts.strideY || opts.stride || fH;
        var pX = opts.padX || opts.pad || 0;
        var pY = opts.padY || opts.pad || 0;
        return new MeanPoolNetwork(fW, fH, sX, sY, pX, pY);
      }

      // Module exports -------------------------------------------------------------


      module.exports = {
        maxpool: maxpool,
        minpool: minpool,
        meanpool: meanpool
      };
    }, { "../../ad": 6, "../../tensor.js": 18, "../network.js": 10 }], 18: [function (require, module, exports) {
      'use strict';

      var assert = require('assert');
      var utils = require('./utils.js');

      // Can swap out different backing stores
      function TypedArrayBackingStore(ArrayType) {
        return {
          new: function _new(n) {
            return new ArrayType(n);
          },
          set: function set(tgt, src, offset) {
            tgt.set(src, offset);
          }
        };
      }
      var ArrayBackingStore = {
        ArrayType: Array,
        new: function _new(n) {
          var a = new Array(n);
          while (n--) {
            a[n] = 0;
          }
          return a;
        },
        set: function set(tgt, src, offset) {
          ;
          for (var i = 0; i < src.length; i++) {
            tgt[i + offset] = src[i];
          }
        }
      };

      // The actual backing store we're using
      var BackingStore = TypedArrayBackingStore(Float64Array);

      function Tensor(dims) {
        this.dims = dims;
        var size = 1;
        var n = dims.length;
        while (n--) {
          size *= dims[n];
        }this.length = size;
        this.data = BackingStore.new(size);
      }

      Object.defineProperties(Tensor.prototype, {
        rank: { get: function get() {
            return this.dims.length;
          } }
      });

      Tensor.prototype.reshape = function (dims) {
        var size = 1;
        var n = dims.length;
        while (n--) {
          size *= dims[n];
        }assert(size === this.length, 'Tensor reshape invalid size');
        this.dims = dims;
        return this;
      };

      Tensor.prototype.fill = function (val) {
        // TODO: Use TypedArray.fill, when it is more broadly supported
        var n = this.length;
        while (n--) {
          this.data[n] = val;
        }return this;
      };

      Tensor.prototype.zero = function () {
        return this.fill(0);
      };

      // Adapted from:
      //    https://github.com/karpathy/convnetjs/blob/master/src/convnet_vol.js
      Tensor.prototype.fillRandom = function () {
        var scale = 1 / this.length;
        var n = this.length;
        while (n--) {
          this.data[n] = utils.gaussianSample(0, scale);
        }return this;
      };

      Tensor.prototype.copy = function (other, offset) {
        offset = offset || 0;
        BackingStore.set(this.data, other.data, offset);
        return this;
      };

      Tensor.prototype.clone = function () {
        var copy = new Tensor(this.dims);
        return copy.copy(this);
      };

      // Make this Tensor refer to the same backing store as other
      Tensor.prototype.refCopy = function (other) {
        this.dims = other.dims;
        this.length = other.length;
        this.data = other.data;
        return this;
      };

      // Create a new Tensor object that refers to the same backing store
      //    as this Tensor object
      Tensor.prototype.refClone = function () {
        var t = Object.create(Tensor.prototype);
        return t.refCopy(this);
      };

      // These are slow; don't use them inside any hot loops (i.e. they're good for
      //    debgugging/translating data to/from other formats, and not much else)
      Tensor.prototype.get = function (coords) {
        var idx = 0;
        var n = this.dims.length;
        for (var i = 0; i < n; i++) {
          idx = idx * this.dims[i] + coords[i];
        }
        return this.data[idx];
      };
      Tensor.prototype.set = function (coords, val) {
        var idx = 0;
        var n = this.dims.length;
        for (var i = 0; i < n; i++) {
          idx = idx * this.dims[i] + coords[i];
        }
        this.data[idx] = val;
      };
      function toArrayRec(tensor, coords) {
        if (coords.length === tensor.rank) {
          return tensor.get(coords);
        } else {
          var dim = coords.length;
          var arr = [];
          for (var i = 0; i < tensor.dims[dim]; i++) {
            arr.push(toArrayRec(tensor, coords.concat([i])));
          }
          return arr;
        }
      }
      Tensor.prototype.toArray = function () {
        return toArrayRec(this, []);
      };
      function fromArrayRec(tensor, coords, x) {
        if (!(x instanceof Array)) {
          tensor.set(coords, x);
        } else {
          var dim = coords.length;
          for (var i = 0; i < tensor.dims[dim]; i++) {
            fromArrayRec(tensor, coords.concat([i]), x[i]);
          }
        }
      }
      Tensor.prototype.fromArray = function (arr) {
        fromArrayRec(this, [], arr);
        return this;
      };

      Tensor.prototype.toString = function () {
        return this.toArray().toString();
      };

      Tensor.prototype.toFlatArray = function () {
        return Array.prototype.slice.call(this.data);
      };
      Tensor.prototype.fromFlatArray = function (arr) {
        BackingStore.set(this.data, arr, 0);
        return this;
      };

      function addUnaryMethod(name, fncode) {
        var fneq = new Function(['var n = this.data.length;', 'while (n--) {', '	var x = this.data[n];', '	this.data[n] = ' + fncode + ';', '}', 'return this;'].join('\n'));
        Tensor.prototype[name + 'eq'] = fneq;
        Tensor.prototype[name] = function () {
          var nt = this.clone();
          return fneq.call(nt);
        };
      }

      function addBinaryMethod(name, fncode) {
        var fneqS = new Function('s', ['var n = this.data.length;', 'var b = s;', 'while (n--) {', '	var a = this.data[n];', '	this.data[n] = ' + fncode + ';', '}', 'return this;'].join('\n'));
        var fneqT = new Function('t', ['var n = this.data.length;', 'while (n--) {', '	var a = this.data[n];', '	var b = t.data[n];', '	this.data[n] = ' + fncode + ';', '}', 'return this;'].join('\n'));

        var fneq = function fneq(x) {
          if (x.constructor === Tensor) return fneqT.call(this, x);else return fneqS.call(this, x);
        };
        Tensor.prototype[name + 'eq'] = fneq;
        Tensor.prototype[name] = function (x) {
          var nt = this.clone();
          return fneq.call(nt, x);
        };
      }

      function addReduction(name, initcode, fncode) {
        Tensor.prototype[name + 'reduce'] = new Function(['var accum = ' + initcode + ';', 'var n = this.data.length;', 'while (n--) {', '	var x = this.data[n];', '	accum = ' + fncode + ';', '}', 'return accum;'].join('\n'));
      }

      addUnaryMethod('neg', '-x');
      addUnaryMethod('round', 'Math.round(x)');
      addUnaryMethod('log', 'Math.log(x)');
      addUnaryMethod('exp', 'Math.exp(x)');
      addUnaryMethod('sqrt', 'Math.sqrt(x)');
      addUnaryMethod('abs', 'Math.abs(x)');
      addUnaryMethod('ceil', 'Math.ceil(x)');
      addUnaryMethod('floor', 'Math.floor(x)');
      addUnaryMethod('cos', 'Math.cos(x)');
      addUnaryMethod('sin', 'Math.sin(x)');
      addUnaryMethod('tan', 'Math.tan(x)');
      addUnaryMethod('acos', 'Math.acos(x)');
      addUnaryMethod('asin', 'Math.asin(x)');
      addUnaryMethod('atan', 'Math.atan(x)');
      addUnaryMethod('cosh', 'Math.cosh(x)');
      addUnaryMethod('sinh', 'Math.sinh(x)');
      addUnaryMethod('tanh', 'Math.tanh(x)');
      addUnaryMethod('acosh', 'Math.acosh(x)');
      addUnaryMethod('asinh', 'Math.asinh(x)');
      addUnaryMethod('atanh', 'Math.atanh(x)');
      addUnaryMethod('sigmoid', '1 / (1 + Math.exp(-x))');
      addUnaryMethod('isFinite', 'isFinite(x)');
      addUnaryMethod('isNaN', 'isNaN(x)');
      addUnaryMethod('invert', '1/x');
      addUnaryMethod('pseudoinvert', 'x === 0 ? 0 : 1/x');

      addBinaryMethod('add', 'a + b');
      addBinaryMethod('sub', 'a - b');
      addBinaryMethod('mul', 'a * b');
      addBinaryMethod('div', 'a / b');
      addBinaryMethod('mod', 'a % b');
      addBinaryMethod('min', 'Math.min(a, b)');
      addBinaryMethod('max', 'Math.max(a, b)');
      addBinaryMethod('pow', 'Math.pow(a, b)');
      addBinaryMethod('atan2', 'Math.atan2(a, b)');
      addBinaryMethod('eq', 'a === b');
      addBinaryMethod('neq', 'a !== b');
      addBinaryMethod('gt', 'a > b');
      addBinaryMethod('ge', 'a >= b');
      addBinaryMethod('lt', 'a < b');
      addBinaryMethod('le', 'a <= b');

      addReduction('sum', '0', 'accum + x');
      addReduction('min', 'Infinity', 'Math.min(accum, x)');
      addReduction('max', '-Infinity', 'Math.max(accum, x)');
      addReduction('all', 'true', 'accum && (x !== 0)');
      addReduction('any', 'false', 'accum || (x !== 0)');

      Tensor.prototype.softmax = function () {
        // Find max elem
        var max = -Infinity;
        var n = this.data.length;
        while (n--) {
          max = Math.max(max, this.data[n]);
        }
        var t = new Tensor(this.dims);
        // Exponentiate, guard against overflow
        n = this.data.length;
        var sum = 0;
        while (n--) {
          t.data[n] = Math.exp(this.data[n] - max);
          sum += t.data[n];
        }
        // Normalize
        n = this.data.length;
        while (n--) {
          t.data[n] /= sum;
        }
        return t;
      };

      // Do the conservative thing, and return a copy for now.
      Tensor.prototype.transpose = function () {
        assert.ok(this.rank === 2);
        var h = this.dims[0];
        var w = this.dims[1];
        var y = new Tensor([w, h]);
        for (var i = 0; i < h; i++) {
          for (var j = 0; j < w; j++) {
            y.data[j * h + i] = this.data[i * w + j];
          }
        }
        return y;
      };

      // Create an N x N diagonal matrix whose diagonal entries
      //    are given by the input N x 1 vector
      Tensor.prototype.diagonal = function () {
        assert.ok(this.rank === 2);
        assert.ok(this.dims[1] === 1);
        var n = this.dims[0];
        var y = new Tensor([n, n]);
        for (var i = 0; i < n; i++) {
          y.data[i * (n + 1)] = this.data[i];
        }
        return y;
      };

      // Matrix inverse.
      // Ported from numeric.js.
      Tensor.prototype.inverse = function () {

        assert.ok(this.rank === 2);
        assert.ok(this.dims[0] === this.dims[1]);
        var n = this.dims[0];

        var Ai, Aj;
        var Ii, Ij;
        var i, j, k, x;

        var A = [];
        for (i = 0; i < n; i++) {
          Ai = new Float64Array(n);
          A.push(Ai);
          for (j = 0; j < n; j++) {
            Ai[j] = this.data[i * n + j];
          }
        }

        // Not using Float64 here as I want the convinience of passing I to
        // fromArray() which doesn't currently work with Float64Array.
        var I = [];
        for (i = 0; i < n; i++) {
          Ii = new Array(n);
          I.push(Ii);
          for (j = 0; j < n; j++) {
            Ii[j] = i === j ? 1 : 0;
          }
        }

        for (j = 0; j < n; ++j) {
          var i0 = -1;
          var v0 = -1;
          for (i = j; i !== n; ++i) {
            k = Math.abs(A[i][j]);
            if (k > v0) {
              i0 = i;v0 = k;
            }
          }
          Aj = A[i0];
          A[i0] = A[j];
          A[j] = Aj;
          Ij = I[i0];
          I[i0] = I[j];
          I[j] = Ij;
          x = Aj[j];
          for (k = j; k !== n; ++k) {
            Aj[k] /= x;
          }
          for (k = n - 1; k !== -1; --k) {
            Ij[k] /= x;
          }
          for (i = n - 1; i !== -1; --i) {
            if (i !== j) {
              Ai = A[i];
              Ii = I[i];
              x = Ai[j];
              for (k = j + 1; k !== n; ++k) {
                Ai[k] -= Aj[k] * x;
              }
              for (k = n - 1; k > 0; --k) {
                Ii[k] -= Ij[k] * x;
                --k;
                Ii[k] -= Ij[k] * x;
              }
              if (k === 0) {
                Ii[0] -= Ij[0] * x;
              }
            }
          }
        }
        return new Tensor([n, n]).fromArray(I);
      };

      // Determinant.
      // Ported from numeric.js.
      Tensor.prototype.determinant = function () {
        assert.ok(this.rank === 2);
        assert.ok(this.dims[0] === this.dims[1]);
        var n = this.dims[0];
        var ret = 1;

        var i, j, k;
        var Aj, Ai, alpha, temp, k1, k2, k3;

        var A = [];
        for (i = 0; i < n; i++) {
          Ai = new Float64Array(n);
          A.push(Ai);
          for (j = 0; j < n; j++) {
            Ai[j] = this.data[i * n + j];
          }
        }

        for (j = 0; j < n - 1; j++) {
          k = j;
          for (i = j + 1; i < n; i++) {
            if (Math.abs(A[i][j]) > Math.abs(A[k][j])) {
              k = i;
            }
          }
          if (k !== j) {
            temp = A[k];
            A[k] = A[j];
            A[j] = temp;
            ret *= -1;
          }
          Aj = A[j];
          for (i = j + 1; i < n; i++) {
            Ai = A[i];
            alpha = Ai[j] / Aj[j];
            for (k = j + 1; k < n - 1; k += 2) {
              k1 = k + 1;
              Ai[k] -= Aj[k] * alpha;
              Ai[k1] -= Aj[k1] * alpha;
            }
            if (k !== n) {
              Ai[k] -= Aj[k] * alpha;
            }
          }
          if (Aj[j] === 0) {
            return 0;
          }
          ret *= Aj[j];
        }
        return ret * A[j][j];
      };

      Tensor.prototype.dot = function (t) {
        var a = this,
            b = t;

        if (a.rank !== 2 || b.rank !== 2) {
          throw new Error('Inputs to dot should have rank = 2.');
        }
        if (a.dims[1] !== b.dims[0]) {
          throw new Error('Dimension mismatch in dot. Inputs have dimension ' + a.dims + ' and ' + b.dims + '.');
        }

        var l = a.dims[1];
        var h = a.dims[0],
            w = b.dims[1];
        var y = new Tensor([h, w]);

        for (var r = 0; r < h; r++) {
          for (var c = 0; c < w; c++) {
            var z = 0;
            for (var i = 0; i < l; i++) {
              z += a.data[r * l + i] * b.data[w * i + c];
            }
            y.data[r * w + c] = z;
          }
        }
        return y;
      };

      Tensor.prototype.cholesky = function () {
        var a = this;
        assert.ok(a.rank === 2 && a.dims[0] === a.dims[1], 'cholesky is only defined for square matrices.');

        // If a isn't positive-definite then the result will silently
        // include NaNs, no warning is given.

        var s;
        var n = a.dims[0];
        var L = new Tensor([n, n]);

        for (var i = 0; i < n; i++) {
          for (var j = 0; j <= i; j++) {
            s = 0;
            for (var k = 0; k < j; k++) {
              s += L.data[i * n + k] * L.data[j * n + k];
            }
            L.data[i * n + j] = i === j ? Math.sqrt(a.data[i * n + i] - s) : 1 / L.data[j * n + j] * (a.data[i * n + j] - s);
          }
        }

        return L;
      };

      // Return a copy of a matrix with the elements above the main diagonal
      // zeroed.
      Tensor.prototype.tril = function () {
        var a = this;
        assert.ok(a.rank === 2 && a.dims[0] === a.dims[1], 'tril is only defined for square matrices.');

        var n = a.dims[0];
        var ret = new Tensor([n, n]);
        for (var i = 0; i < n; i++) {
          for (var j = 0; j <= i; j++) {
            ret.data[i * n + j] = a.data[i * n + j];
          }
        }
        return ret;
      };

      module.exports = Tensor;
    }, { "./utils.js": 19, "assert": 20 }], 19: [function (require, module, exports) {
      'use strict';

      function gaussianSample(mu, sigma) {
        var u, v, x, y, q;
        do {
          u = 1 - Math.random();
          v = 1.7156 * (Math.random() - 0.5);
          x = u - 0.449871;
          y = Math.abs(v) + 0.386595;
          q = x * x + y * (0.196 * y - 0.25472 * x);
        } while (q >= 0.27597 && (q > 0.27846 || v * v > -4 * u * u * Math.log(u)));
        return mu + sigma * v / u;
      }

      function deduplicate(list) {
        var retlist = [];
        for (var i = 0; i < list.length; i++) {
          var item = list[i];
          if (retlist.indexOf(item) === -1) {
            retlist.push(item);
          }
        }
        return retlist;
      }

      // source objects from which to copy are in arguments[1] - arguments[arguments.length-1]
      function mergeObjects(tgt) {
        tgt = tgt || {};
        for (var i = 1; i < arguments.length; i++) {
          var src = arguments[i];
          for (var prop in src) {
            tgt[prop] = src[prop];
          }
        }
        return tgt;
      }

      function cloneObject(obj) {
        return mergeObjects({}, obj);
      }

      function mergeDefaults(obj, defaults) {
        return mergeObjects({}, defaults, obj);
      }

      module.exports = {
        gaussianSample: gaussianSample,
        deduplicate: deduplicate,
        mergeObjects: mergeObjects,
        cloneObject: cloneObject,
        mergeDefaults: mergeDefaults
      };
    }, {}], 20: [function (require, module, exports) {
      (function (global) {
        'use strict';

        // compare and isBuffer taken from https://github.com/feross/buffer/blob/680e9e5e488f22aac27599a57dc844a6315928dd/index.js
        // original notice:

        /*!
         * The buffer module from node.js, for the browser.
         *
         * @author   Feross Aboukhadijeh <feross@feross.org> <http://feross.org>
         * @license  MIT
         */

        function compare(a, b) {
          if (a === b) {
            return 0;
          }

          var x = a.length;
          var y = b.length;

          for (var i = 0, len = Math.min(x, y); i < len; ++i) {
            if (a[i] !== b[i]) {
              x = a[i];
              y = b[i];
              break;
            }
          }

          if (x < y) {
            return -1;
          }
          if (y < x) {
            return 1;
          }
          return 0;
        }
        function isBuffer(b) {
          if (global.Buffer && typeof global.Buffer.isBuffer === 'function') {
            return global.Buffer.isBuffer(b);
          }
          return !!(b != null && b._isBuffer);
        }

        // based on node assert, original notice:

        // http://wiki.commonjs.org/wiki/Unit_Testing/1.0
        //
        // THIS IS NOT TESTED NOR LIKELY TO WORK OUTSIDE V8!
        //
        // Originally from narwhal.js (http://narwhaljs.org)
        // Copyright (c) 2009 Thomas Robinson <280north.com>
        //
        // Permission is hereby granted, free of charge, to any person obtaining a copy
        // of this software and associated documentation files (the 'Software'), to
        // deal in the Software without restriction, including without limitation the
        // rights to use, copy, modify, merge, publish, distribute, sublicense, and/or
        // sell copies of the Software, and to permit persons to whom the Software is
        // furnished to do so, subject to the following conditions:
        //
        // The above copyright notice and this permission notice shall be included in
        // all copies or substantial portions of the Software.
        //
        // THE SOFTWARE IS PROVIDED 'AS IS', WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
        // IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
        // FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
        // AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN
        // ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION
        // WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

        var util = require('util/');
        var hasOwn = Object.prototype.hasOwnProperty;
        var pSlice = Array.prototype.slice;
        var functionsHaveNames = function () {
          return function foo() {}.name === 'foo';
        }();
        function pToString(obj) {
          return Object.prototype.toString.call(obj);
        }
        function isView(arrbuf) {
          if (isBuffer(arrbuf)) {
            return false;
          }
          if (typeof global.ArrayBuffer !== 'function') {
            return false;
          }
          if (typeof ArrayBuffer.isView === 'function') {
            return ArrayBuffer.isView(arrbuf);
          }
          if (!arrbuf) {
            return false;
          }
          if (arrbuf instanceof DataView) {
            return true;
          }
          if (arrbuf.buffer && arrbuf.buffer instanceof ArrayBuffer) {
            return true;
          }
          return false;
        }
        // 1. The assert module provides functions that throw
        // AssertionError's when particular conditions are not met. The
        // assert module must conform to the following interface.

        var assert = module.exports = ok;

        // 2. The AssertionError is defined in assert.
        // new assert.AssertionError({ message: message,
        //                             actual: actual,
        //                             expected: expected })

        var regex = /\s*function\s+([^\(\s]*)\s*/;
        // based on https://github.com/ljharb/function.prototype.name/blob/adeeeec8bfcc6068b187d7d9fb3d5bb1d3a30899/implementation.js
        function getName(func) {
          if (!util.isFunction(func)) {
            return;
          }
          if (functionsHaveNames) {
            return func.name;
          }
          var str = func.toString();
          var match = str.match(regex);
          return match && match[1];
        }
        assert.AssertionError = function AssertionError(options) {
          this.name = 'AssertionError';
          this.actual = options.actual;
          this.expected = options.expected;
          this.operator = options.operator;
          if (options.message) {
            this.message = options.message;
            this.generatedMessage = false;
          } else {
            this.message = getMessage(this);
            this.generatedMessage = true;
          }
          var stackStartFunction = options.stackStartFunction || fail;
          if (Error.captureStackTrace) {
            Error.captureStackTrace(this, stackStartFunction);
          } else {
            // non v8 browsers so we can have a stacktrace
            var err = new Error();
            if (err.stack) {
              var out = err.stack;

              // try to strip useless frames
              var fn_name = getName(stackStartFunction);
              var idx = out.indexOf('\n' + fn_name);
              if (idx >= 0) {
                // once we have located the function frame
                // we need to strip out everything before it (and its line)
                var next_line = out.indexOf('\n', idx + 1);
                out = out.substring(next_line + 1);
              }

              this.stack = out;
            }
          }
        };

        // assert.AssertionError instanceof Error
        util.inherits(assert.AssertionError, Error);

        function truncate(s, n) {
          if (typeof s === 'string') {
            return s.length < n ? s : s.slice(0, n);
          } else {
            return s;
          }
        }
        function inspect(something) {
          if (functionsHaveNames || !util.isFunction(something)) {
            return util.inspect(something);
          }
          var rawname = getName(something);
          var name = rawname ? ': ' + rawname : '';
          return '[Function' + name + ']';
        }
        function getMessage(self) {
          return truncate(inspect(self.actual), 128) + ' ' + self.operator + ' ' + truncate(inspect(self.expected), 128);
        }

        // At present only the three keys mentioned above are used and
        // understood by the spec. Implementations or sub modules can pass
        // other keys to the AssertionError's constructor - they will be
        // ignored.

        // 3. All of the following functions must throw an AssertionError
        // when a corresponding condition is not met, with a message that
        // may be undefined if not provided.  All assertion methods provide
        // both the actual and expected values to the assertion error for
        // display purposes.

        function fail(actual, expected, message, operator, stackStartFunction) {
          throw new assert.AssertionError({
            message: message,
            actual: actual,
            expected: expected,
            operator: operator,
            stackStartFunction: stackStartFunction
          });
        }

        // EXTENSION! allows for well behaved errors defined elsewhere.
        assert.fail = fail;

        // 4. Pure assertion tests whether a value is truthy, as determined
        // by !!guard.
        // assert.ok(guard, message_opt);
        // This statement is equivalent to assert.equal(true, !!guard,
        // message_opt);. To test strictly for the value true, use
        // assert.strictEqual(true, guard, message_opt);.

        function ok(value, message) {
          if (!value) fail(value, true, message, '==', assert.ok);
        }
        assert.ok = ok;

        // 5. The equality assertion tests shallow, coercive equality with
        // ==.
        // assert.equal(actual, expected, message_opt);

        assert.equal = function equal(actual, expected, message) {
          if (actual != expected) fail(actual, expected, message, '==', assert.equal);
        };

        // 6. The non-equality assertion tests for whether two objects are not equal
        // with != assert.notEqual(actual, expected, message_opt);

        assert.notEqual = function notEqual(actual, expected, message) {
          if (actual == expected) {
            fail(actual, expected, message, '!=', assert.notEqual);
          }
        };

        // 7. The equivalence assertion tests a deep equality relation.
        // assert.deepEqual(actual, expected, message_opt);

        assert.deepEqual = function deepEqual(actual, expected, message) {
          if (!_deepEqual(actual, expected, false)) {
            fail(actual, expected, message, 'deepEqual', assert.deepEqual);
          }
        };

        assert.deepStrictEqual = function deepStrictEqual(actual, expected, message) {
          if (!_deepEqual(actual, expected, true)) {
            fail(actual, expected, message, 'deepStrictEqual', assert.deepStrictEqual);
          }
        };

        function _deepEqual(actual, expected, strict, memos) {
          // 7.1. All identical values are equivalent, as determined by ===.
          if (actual === expected) {
            return true;
          } else if (isBuffer(actual) && isBuffer(expected)) {
            return compare(actual, expected) === 0;

            // 7.2. If the expected value is a Date object, the actual value is
            // equivalent if it is also a Date object that refers to the same time.
          } else if (util.isDate(actual) && util.isDate(expected)) {
            return actual.getTime() === expected.getTime();

            // 7.3 If the expected value is a RegExp object, the actual value is
            // equivalent if it is also a RegExp object with the same source and
            // properties (`global`, `multiline`, `lastIndex`, `ignoreCase`).
          } else if (util.isRegExp(actual) && util.isRegExp(expected)) {
            return actual.source === expected.source && actual.global === expected.global && actual.multiline === expected.multiline && actual.lastIndex === expected.lastIndex && actual.ignoreCase === expected.ignoreCase;

            // 7.4. Other pairs that do not both pass typeof value == 'object',
            // equivalence is determined by ==.
          } else if ((actual === null || (typeof actual === "undefined" ? "undefined" : _typeof2(actual)) !== 'object') && (expected === null || (typeof expected === "undefined" ? "undefined" : _typeof2(expected)) !== 'object')) {
            return strict ? actual === expected : actual == expected;

            // If both values are instances of typed arrays, wrap their underlying
            // ArrayBuffers in a Buffer each to increase performance
            // This optimization requires the arrays to have the same type as checked by
            // Object.prototype.toString (aka pToString). Never perform binary
            // comparisons for Float*Arrays, though, since e.g. +0 === -0 but their
            // bit patterns are not identical.
          } else if (isView(actual) && isView(expected) && pToString(actual) === pToString(expected) && !(actual instanceof Float32Array || actual instanceof Float64Array)) {
            return compare(new Uint8Array(actual.buffer), new Uint8Array(expected.buffer)) === 0;

            // 7.5 For all other Object pairs, including Array objects, equivalence is
            // determined by having the same number of owned properties (as verified
            // with Object.prototype.hasOwnProperty.call), the same set of keys
            // (although not necessarily the same order), equivalent values for every
            // corresponding key, and an identical 'prototype' property. Note: this
            // accounts for both named and indexed properties on Arrays.
          } else if (isBuffer(actual) !== isBuffer(expected)) {
            return false;
          } else {
            memos = memos || { actual: [], expected: [] };

            var actualIndex = memos.actual.indexOf(actual);
            if (actualIndex !== -1) {
              if (actualIndex === memos.expected.indexOf(expected)) {
                return true;
              }
            }

            memos.actual.push(actual);
            memos.expected.push(expected);

            return objEquiv(actual, expected, strict, memos);
          }
        }

        function isArguments(object) {
          return Object.prototype.toString.call(object) == '[object Arguments]';
        }

        function objEquiv(a, b, strict, actualVisitedObjects) {
          if (a === null || a === undefined || b === null || b === undefined) return false;
          // if one is a primitive, the other must be same
          if (util.isPrimitive(a) || util.isPrimitive(b)) return a === b;
          if (strict && Object.getPrototypeOf(a) !== Object.getPrototypeOf(b)) return false;
          var aIsArgs = isArguments(a);
          var bIsArgs = isArguments(b);
          if (aIsArgs && !bIsArgs || !aIsArgs && bIsArgs) return false;
          if (aIsArgs) {
            a = pSlice.call(a);
            b = pSlice.call(b);
            return _deepEqual(a, b, strict);
          }
          var ka = objectKeys(a);
          var kb = objectKeys(b);
          var key, i;
          // having the same number of owned properties (keys incorporates
          // hasOwnProperty)
          if (ka.length !== kb.length) return false;
          //the same set of keys (although not necessarily the same order),
          ka.sort();
          kb.sort();
          //~~~cheap key test
          for (i = ka.length - 1; i >= 0; i--) {
            if (ka[i] !== kb[i]) return false;
          }
          //equivalent values for every corresponding key, and
          //~~~possibly expensive deep test
          for (i = ka.length - 1; i >= 0; i--) {
            key = ka[i];
            if (!_deepEqual(a[key], b[key], strict, actualVisitedObjects)) return false;
          }
          return true;
        }

        // 8. The non-equivalence assertion tests for any deep inequality.
        // assert.notDeepEqual(actual, expected, message_opt);

        assert.notDeepEqual = function notDeepEqual(actual, expected, message) {
          if (_deepEqual(actual, expected, false)) {
            fail(actual, expected, message, 'notDeepEqual', assert.notDeepEqual);
          }
        };

        assert.notDeepStrictEqual = notDeepStrictEqual;
        function notDeepStrictEqual(actual, expected, message) {
          if (_deepEqual(actual, expected, true)) {
            fail(actual, expected, message, 'notDeepStrictEqual', notDeepStrictEqual);
          }
        }

        // 9. The strict equality assertion tests strict equality, as determined by ===.
        // assert.strictEqual(actual, expected, message_opt);

        assert.strictEqual = function strictEqual(actual, expected, message) {
          if (actual !== expected) {
            fail(actual, expected, message, '===', assert.strictEqual);
          }
        };

        // 10. The strict non-equality assertion tests for strict inequality, as
        // determined by !==.  assert.notStrictEqual(actual, expected, message_opt);

        assert.notStrictEqual = function notStrictEqual(actual, expected, message) {
          if (actual === expected) {
            fail(actual, expected, message, '!==', assert.notStrictEqual);
          }
        };

        function expectedException(actual, expected) {
          if (!actual || !expected) {
            return false;
          }

          if (Object.prototype.toString.call(expected) == '[object RegExp]') {
            return expected.test(actual);
          }

          try {
            if (actual instanceof expected) {
              return true;
            }
          } catch (e) {
            // Ignore.  The instanceof check doesn't work for arrow functions.
          }

          if (Error.isPrototypeOf(expected)) {
            return false;
          }

          return expected.call({}, actual) === true;
        }

        function _tryBlock(block) {
          var error;
          try {
            block();
          } catch (e) {
            error = e;
          }
          return error;
        }

        function _throws(shouldThrow, block, expected, message) {
          var actual;

          if (typeof block !== 'function') {
            throw new TypeError('"block" argument must be a function');
          }

          if (typeof expected === 'string') {
            message = expected;
            expected = null;
          }

          actual = _tryBlock(block);

          message = (expected && expected.name ? ' (' + expected.name + ').' : '.') + (message ? ' ' + message : '.');

          if (shouldThrow && !actual) {
            fail(actual, expected, 'Missing expected exception' + message);
          }

          var userProvidedMessage = typeof message === 'string';
          var isUnwantedException = !shouldThrow && util.isError(actual);
          var isUnexpectedException = !shouldThrow && actual && !expected;

          if (isUnwantedException && userProvidedMessage && expectedException(actual, expected) || isUnexpectedException) {
            fail(actual, expected, 'Got unwanted exception' + message);
          }

          if (shouldThrow && actual && expected && !expectedException(actual, expected) || !shouldThrow && actual) {
            throw actual;
          }
        }

        // 11. Expected to throw an error:
        // assert.throws(block, Error_opt, message_opt);

        assert.throws = function (block, /*optional*/error, /*optional*/message) {
          _throws(true, block, error, message);
        };

        // EXTENSION! This is annoying to write outside this module.
        assert.doesNotThrow = function (block, /*optional*/error, /*optional*/message) {
          _throws(false, block, error, message);
        };

        assert.ifError = function (err) {
          if (err) throw err;
        };

        var objectKeys = Object.keys || function (obj) {
          var keys = [];
          for (var key in obj) {
            if (hasOwn.call(obj, key)) keys.push(key);
          }
          return keys;
        };
      }).call(this, typeof global !== "undefined" ? global : typeof self !== "undefined" ? self : typeof window !== "undefined" ? window : {});
    }, { "util/": 70 }], 21: [function (require, module, exports) {
      /*! geolib 2.0.23 by Manuel Bieh
      * Library to provide geo functions like distance calculation,
      * conversion of decimal coordinates to sexagesimal and vice versa, etc.
      * WGS 84 (World Geodetic System 1984)
      * 
      * @author Manuel Bieh
      * @url http://www.manuelbieh.com/
      * @version 2.0.23
      * @license MIT 
      **/;(function (global, undefined) {

        "use strict";

        function Geolib() {}

        // Constants
        Geolib.TO_RAD = Math.PI / 180;
        Geolib.TO_DEG = 180 / Math.PI;
        Geolib.PI_X2 = Math.PI * 2;
        Geolib.PI_DIV4 = Math.PI / 4;

        // Setting readonly defaults
        var geolib = Object.create(Geolib.prototype, {
          version: {
            value: "2.0.23"
          },
          radius: {
            value: 6378137
          },
          minLat: {
            value: -90
          },
          maxLat: {
            value: 90
          },
          minLon: {
            value: -180
          },
          maxLon: {
            value: 180
          },
          sexagesimalPattern: {
            value: /^([0-9]{1,3})°\s*([0-9]{1,3}(?:\.(?:[0-9]{1,2}))?)'\s*(([0-9]{1,3}(\.([0-9]{1,4}))?)"\s*)?([NEOSW]?)$/
          },
          measures: {
            value: Object.create(Object.prototype, {
              "m": { value: 1 },
              "km": { value: 0.001 },
              "cm": { value: 100 },
              "mm": { value: 1000 },
              "mi": { value: 1 / 1609.344 },
              "sm": { value: 1 / 1852.216 },
              "ft": { value: 100 / 30.48 },
              "in": { value: 100 / 2.54 },
              "yd": { value: 1 / 0.9144 }
            })
          },
          prototype: {
            value: Geolib.prototype
          },
          extend: {
            value: function value(methods, overwrite) {
              for (var prop in methods) {
                if (typeof geolib.prototype[prop] === 'undefined' || overwrite === true) {
                  if (typeof methods[prop] === 'function' && typeof methods[prop].bind === 'function') {
                    geolib.prototype[prop] = methods[prop].bind(geolib);
                  } else {
                    geolib.prototype[prop] = methods[prop];
                  }
                }
              }
            }
          }
        });

        if (typeof Number.prototype.toRad === 'undefined') {
          Number.prototype.toRad = function () {
            return this * Geolib.TO_RAD;
          };
        }

        if (typeof Number.prototype.toDeg === 'undefined') {
          Number.prototype.toDeg = function () {
            return this * Geolib.TO_DEG;
          };
        }

        // Here comes the magic
        geolib.extend({

          decimal: {},

          sexagesimal: {},

          distance: null,

          getKeys: function getKeys(point) {

            // GeoJSON Array [longitude, latitude(, elevation)]
            if (Object.prototype.toString.call(point) == '[object Array]') {

              return {
                longitude: point.length >= 1 ? 0 : undefined,
                latitude: point.length >= 2 ? 1 : undefined,
                elevation: point.length >= 3 ? 2 : undefined
              };
            }

            var getKey = function getKey(possibleValues) {

              var key;

              possibleValues.every(function (val) {
                // TODO: check if point is an object
                if ((typeof point === "undefined" ? "undefined" : _typeof2(point)) != 'object') {
                  return true;
                }
                return point.hasOwnProperty(val) ? function () {
                  key = val;return false;
                }() : true;
              });

              return key;
            };

            var longitude = getKey(['lng', 'lon', 'longitude']);
            var latitude = getKey(['lat', 'latitude']);
            var elevation = getKey(['alt', 'altitude', 'elevation', 'elev']);

            // return undefined if not at least one valid property was found
            if (typeof latitude == 'undefined' && typeof longitude == 'undefined' && typeof elevation == 'undefined') {
              return undefined;
            }

            return {
              latitude: latitude,
              longitude: longitude,
              elevation: elevation
            };
          },

          // returns latitude of a given point, converted to decimal
          // set raw to true to avoid conversion
          getLat: function getLat(point, raw) {
            return raw === true ? point[this.getKeys(point).latitude] : this.useDecimal(point[this.getKeys(point).latitude]);
          },

          // Alias for getLat
          latitude: function latitude(point) {
            return this.getLat.call(this, point);
          },

          // returns longitude of a given point, converted to decimal
          // set raw to true to avoid conversion
          getLon: function getLon(point, raw) {
            return raw === true ? point[this.getKeys(point).longitude] : this.useDecimal(point[this.getKeys(point).longitude]);
          },

          // Alias for getLon
          longitude: function longitude(point) {
            return this.getLon.call(this, point);
          },

          getElev: function getElev(point) {
            return point[this.getKeys(point).elevation];
          },

          // Alias for getElev
          elevation: function elevation(point) {
            return this.getElev.call(this, point);
          },

          coords: function coords(point, raw) {

            var retval = {
              latitude: raw === true ? point[this.getKeys(point).latitude] : this.useDecimal(point[this.getKeys(point).latitude]),
              longitude: raw === true ? point[this.getKeys(point).longitude] : this.useDecimal(point[this.getKeys(point).longitude])
            };

            var elev = point[this.getKeys(point).elevation];

            if (typeof elev !== 'undefined') {
              retval['elevation'] = elev;
            }

            return retval;
          },

          // Alias for coords
          ll: function ll(point, raw) {
            return this.coords.call(this, point, raw);
          },

          // checks if a variable contains a valid latlong object
          validate: function validate(point) {

            var keys = this.getKeys(point);

            if (typeof keys === 'undefined' || typeof keys.latitude === 'undefined' || keys.longitude === 'undefined') {
              return false;
            }

            var lat = point[keys.latitude];
            var lng = point[keys.longitude];

            if (typeof lat === 'undefined' || !this.isDecimal(lat) && !this.isSexagesimal(lat)) {
              return false;
            }

            if (typeof lng === 'undefined' || !this.isDecimal(lng) && !this.isSexagesimal(lng)) {
              return false;
            }

            lat = this.useDecimal(lat);
            lng = this.useDecimal(lng);

            if (lat < this.minLat || lat > this.maxLat || lng < this.minLon || lng > this.maxLon) {
              return false;
            }

            return true;
          },

          /**
          * Calculates geodetic distance between two points specified by latitude/longitude using
          * Vincenty inverse formula for ellipsoids
          * Vincenty Inverse Solution of Geodesics on the Ellipsoid (c) Chris Veness 2002-2010
          * (Licensed under CC BY 3.0)
          *
          * @param    object    Start position {latitude: 123, longitude: 123}
          * @param    object    End position {latitude: 123, longitude: 123}
          * @param    integer   Accuracy (in meters)
          * @param    integer   Precision (in decimal cases)
          * @return   integer   Distance (in meters)
          */
          getDistance: function getDistance(start, end, accuracy, precision) {

            accuracy = Math.floor(accuracy) || 1;
            precision = Math.floor(precision) || 0;

            var s = this.coords(start);
            var e = this.coords(end);

            var a = 6378137,
                b = 6356752.314245,
                f = 1 / 298.257223563; // WGS-84 ellipsoid params
            var L = (e['longitude'] - s['longitude']).toRad();

            var cosSigma, sigma, sinAlpha, cosSqAlpha, cos2SigmaM, sinSigma;

            var U1 = Math.atan((1 - f) * Math.tan(parseFloat(s['latitude']).toRad()));
            var U2 = Math.atan((1 - f) * Math.tan(parseFloat(e['latitude']).toRad()));
            var sinU1 = Math.sin(U1),
                cosU1 = Math.cos(U1);
            var sinU2 = Math.sin(U2),
                cosU2 = Math.cos(U2);

            var lambda = L,
                lambdaP,
                iterLimit = 100;
            do {
              var sinLambda = Math.sin(lambda),
                  cosLambda = Math.cos(lambda);
              sinSigma = Math.sqrt(cosU2 * sinLambda * (cosU2 * sinLambda) + (cosU1 * sinU2 - sinU1 * cosU2 * cosLambda) * (cosU1 * sinU2 - sinU1 * cosU2 * cosLambda));
              if (sinSigma === 0) {
                return geolib.distance = 0; // co-incident points
              }

              cosSigma = sinU1 * sinU2 + cosU1 * cosU2 * cosLambda;
              sigma = Math.atan2(sinSigma, cosSigma);
              sinAlpha = cosU1 * cosU2 * sinLambda / sinSigma;
              cosSqAlpha = 1 - sinAlpha * sinAlpha;
              cos2SigmaM = cosSigma - 2 * sinU1 * sinU2 / cosSqAlpha;

              if (isNaN(cos2SigmaM)) {
                cos2SigmaM = 0; // equatorial line: cosSqAlpha=0 (§6)
              }
              var C = f / 16 * cosSqAlpha * (4 + f * (4 - 3 * cosSqAlpha));
              lambdaP = lambda;
              lambda = L + (1 - C) * f * sinAlpha * (sigma + C * sinSigma * (cos2SigmaM + C * cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM)));
            } while (Math.abs(lambda - lambdaP) > 1e-12 && --iterLimit > 0);

            if (iterLimit === 0) {
              return NaN; // formula failed to converge
            }

            var uSq = cosSqAlpha * (a * a - b * b) / (b * b);

            var A = 1 + uSq / 16384 * (4096 + uSq * (-768 + uSq * (320 - 175 * uSq)));

            var B = uSq / 1024 * (256 + uSq * (-128 + uSq * (74 - 47 * uSq)));

            var deltaSigma = B * sinSigma * (cos2SigmaM + B / 4 * (cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM) - B / 6 * cos2SigmaM * (-3 + 4 * sinSigma * sinSigma) * (-3 + 4 * cos2SigmaM * cos2SigmaM)));

            var distance = b * A * (sigma - deltaSigma);

            distance = distance.toFixed(precision); // round to 1mm precision

            //if (start.hasOwnProperty(elevation) && end.hasOwnProperty(elevation)) {
            if (typeof this.elevation(start) !== 'undefined' && typeof this.elevation(end) !== 'undefined') {
              var climb = Math.abs(this.elevation(start) - this.elevation(end));
              distance = Math.sqrt(distance * distance + climb * climb);
            }

            return this.distance = Math.round(distance * Math.pow(10, precision) / accuracy) * accuracy / Math.pow(10, precision);

            /*
            // note: to return initial/final bearings in addition to distance, use something like:
            var fwdAz = Math.atan2(cosU2*sinLambda,  cosU1*sinU2-sinU1*cosU2*cosLambda);
            var revAz = Math.atan2(cosU1*sinLambda, -sinU1*cosU2+cosU1*sinU2*cosLambda);
             return { distance: s, initialBearing: fwdAz.toDeg(), finalBearing: revAz.toDeg() };
            */
          },

          /**
          * Calculates the distance between two spots.
          * This method is more simple but also far more inaccurate
          *
          * @param    object    Start position {latitude: 123, longitude: 123}
          * @param    object    End position {latitude: 123, longitude: 123}
          * @param    integer   Accuracy (in meters)
          * @return   integer   Distance (in meters)
          */
          getDistanceSimple: function getDistanceSimple(start, end, accuracy) {

            accuracy = Math.floor(accuracy) || 1;

            var distance = Math.round(Math.acos(Math.sin(this.latitude(end).toRad()) * Math.sin(this.latitude(start).toRad()) + Math.cos(this.latitude(end).toRad()) * Math.cos(this.latitude(start).toRad()) * Math.cos(this.longitude(start).toRad() - this.longitude(end).toRad())) * this.radius);

            return geolib.distance = Math.floor(Math.round(distance / accuracy) * accuracy);
          },

          /**
              * Calculates the center of a collection of geo coordinates
              *
              * @param        array       Collection of coords [{latitude: 0.0, longitude: 0.0}, {latitude: 0.0, longitude: "8° 30' W"}, ...]
              * @return       object      {latitude: centerLat, longitude: centerLng}
              */
          getCenter: function getCenter(coords) {

            var coordsArray = coords;
            if ((typeof coords === "undefined" ? "undefined" : _typeof2(coords)) === 'object' && !(coords instanceof Array)) {

              coordsArray = [];

              for (var key in coords) {
                coordsArray.push(this.coords(coords[key]));
              }
            }

            if (!coordsArray.length) {
              return false;
            }

            var X = 0.0;
            var Y = 0.0;
            var Z = 0.0;
            var lat, lon, hyp;

            coordsArray.forEach(function (coord) {

              lat = this.latitude(coord).toRad();
              lon = this.longitude(coord).toRad();

              X += Math.cos(lat) * Math.cos(lon);
              Y += Math.cos(lat) * Math.sin(lon);
              Z += Math.sin(lat);
            }, this);

            var nb_coords = coordsArray.length;
            X = X / nb_coords;
            Y = Y / nb_coords;
            Z = Z / nb_coords;

            lon = Math.atan2(Y, X);
            hyp = Math.sqrt(X * X + Y * Y);
            lat = Math.atan2(Z, hyp);

            return {
              latitude: (lat * Geolib.TO_DEG).toFixed(6),
              longitude: (lon * Geolib.TO_DEG).toFixed(6)
            };
          },

          /**
          * Gets the max and min, latitude, longitude, and elevation (if provided).
          * @param        array       array with coords e.g. [{latitude: 0.0, longitude: 0.0}, {latitude: 123, longitude: 123}, ...]
          * @return   object      {maxLat: maxLat,
          *                     minLat: minLat
          *                     maxLng: maxLng,
          *                     minLng: minLng,
          *                     maxElev: maxElev,
          *                     minElev: minElev}
          */
          getBounds: function getBounds(coords) {

            if (!coords.length) {
              return false;
            }

            var useElevation = this.elevation(coords[0]);

            var stats = {
              maxLat: -Infinity,
              minLat: Infinity,
              maxLng: -Infinity,
              minLng: Infinity
            };

            if (typeof useElevation != 'undefined') {
              stats.maxElev = 0;
              stats.minElev = Infinity;
            }

            for (var i = 0, l = coords.length; i < l; ++i) {

              stats.maxLat = Math.max(this.latitude(coords[i]), stats.maxLat);
              stats.minLat = Math.min(this.latitude(coords[i]), stats.minLat);
              stats.maxLng = Math.max(this.longitude(coords[i]), stats.maxLng);
              stats.minLng = Math.min(this.longitude(coords[i]), stats.minLng);

              if (useElevation) {
                stats.maxElev = Math.max(this.elevation(coords[i]), stats.maxElev);
                stats.minElev = Math.min(this.elevation(coords[i]), stats.minElev);
              }
            }

            return stats;
          },

          /**
          * Calculates the center of the bounds of geo coordinates.
          *
          * On polygons like political borders (eg. states)
          * this may gives a closer result to human expectation, than `getCenter`,
          * because that function can be disturbed by uneven distribution of
          * point in different sides.
          * Imagine the US state Oklahoma: `getCenter` on that gives a southern
          * point, because the southern border contains a lot more nodes,
          * than the others.
          *
          * @param        array       Collection of coords [{latitude: 0.0, longitude: 0.0}, {latitude: 0.0, longitude: "8° 30' W"}, ...]
          * @return       object      {latitude: centerLat, longitude: centerLng}
          */
          getCenterOfBounds: function getCenterOfBounds(coords) {
            var b = this.getBounds(coords);
            var latitude = b.minLat + (b.maxLat - b.minLat) / 2;
            var longitude = b.minLng + (b.maxLng - b.minLng) / 2;
            return {
              latitude: parseFloat(latitude.toFixed(6)),
              longitude: parseFloat(longitude.toFixed(6))
            };
          },

          /**
          * Computes the bounding coordinates of all points on the surface
          * of the earth less than or equal to the specified great circle
          * distance.
          *
          * @param object Point position {latitude: 123, longitude: 123}
          * @param number Distance (in meters).
          * @return array Collection of two points defining the SW and NE corners.
          */
          getBoundsOfDistance: function getBoundsOfDistance(point, distance) {

            var latitude = this.latitude(point);
            var longitude = this.longitude(point);

            var radLat = latitude.toRad();
            var radLon = longitude.toRad();

            var radDist = distance / this.radius;
            var minLat = radLat - radDist;
            var maxLat = radLat + radDist;

            var MAX_LAT_RAD = this.maxLat.toRad();
            var MIN_LAT_RAD = this.minLat.toRad();
            var MAX_LON_RAD = this.maxLon.toRad();
            var MIN_LON_RAD = this.minLon.toRad();

            var minLon;
            var maxLon;

            if (minLat > MIN_LAT_RAD && maxLat < MAX_LAT_RAD) {

              var deltaLon = Math.asin(Math.sin(radDist) / Math.cos(radLat));
              minLon = radLon - deltaLon;

              if (minLon < MIN_LON_RAD) {
                minLon += Geolib.PI_X2;
              }

              maxLon = radLon + deltaLon;

              if (maxLon > MAX_LON_RAD) {
                maxLon -= Geolib.PI_X2;
              }
            } else {
              // A pole is within the distance.
              minLat = Math.max(minLat, MIN_LAT_RAD);
              maxLat = Math.min(maxLat, MAX_LAT_RAD);
              minLon = MIN_LON_RAD;
              maxLon = MAX_LON_RAD;
            }

            return [
            // Southwest
            {
              latitude: minLat.toDeg(),
              longitude: minLon.toDeg()
            },
            // Northeast
            {
              latitude: maxLat.toDeg(),
              longitude: maxLon.toDeg()
            }];
          },

          /**
          * Checks whether a point is inside of a polygon or not.
          * Note that the polygon coords must be in correct order!
          *
          * @param        object      coordinate to check e.g. {latitude: 0.0, longitude: 0.0}
          * @param        array       array with coords e.g. [{latitude: 0.0, longitude: 0.0}, {latitude: 123, longitude: 123}, ...]
          * @return       bool        true if the coordinate is inside the given polygon
          */
          isPointInside: function isPointInside(latlng, coords) {

            for (var c = false, i = -1, l = coords.length, j = l - 1; ++i < l; j = i) {

              if ((this.longitude(coords[i]) <= this.longitude(latlng) && this.longitude(latlng) < this.longitude(coords[j]) || this.longitude(coords[j]) <= this.longitude(latlng) && this.longitude(latlng) < this.longitude(coords[i])) && this.latitude(latlng) < (this.latitude(coords[j]) - this.latitude(coords[i])) * (this.longitude(latlng) - this.longitude(coords[i])) / (this.longitude(coords[j]) - this.longitude(coords[i])) + this.latitude(coords[i])) {
                c = !c;
              }
            }

            return c;
          },

          /**
           * Pre calculate the polygon coords, to speed up the point inside check.
           * Use this function before calling isPointInsideWithPreparedPolygon()
           * @see          Algorythm from http://alienryderflex.com/polygon/
           * @param        array       array with coords e.g. [{latitude: 0.0, longitude: 0.0}, {latitude: 123, longitude: 123}, ...]
           */
          preparePolygonForIsPointInsideOptimized: function preparePolygonForIsPointInsideOptimized(coords) {

            for (var i = 0, j = coords.length - 1; i < coords.length; i++) {

              if (this.longitude(coords[j]) === this.longitude(coords[i])) {

                coords[i].constant = this.latitude(coords[i]);
                coords[i].multiple = 0;
              } else {

                coords[i].constant = this.latitude(coords[i]) - this.longitude(coords[i]) * this.latitude(coords[j]) / (this.longitude(coords[j]) - this.longitude(coords[i])) + this.longitude(coords[i]) * this.latitude(coords[i]) / (this.longitude(coords[j]) - this.longitude(coords[i]));

                coords[i].multiple = (this.latitude(coords[j]) - this.latitude(coords[i])) / (this.longitude(coords[j]) - this.longitude(coords[i]));
              }

              j = i;
            }
          },

          /**
           * Checks whether a point is inside of a polygon or not.
           * "This is useful if you have many points that need to be tested against the same (static) polygon."
           * Please call the function preparePolygonForIsPointInsideOptimized() with the same coords object before using this function.
           * Note that the polygon coords must be in correct order!
           *
           * @see          Algorythm from http://alienryderflex.com/polygon/
           *
           * @param     object      coordinate to check e.g. {latitude: 0.0, longitude: 0.0}
           * @param     array       array with coords e.g. [{latitude: 0.0, longitude: 0.0}, {latitude: 123, longitude: 123}, ...]
           * @return        bool        true if the coordinate is inside the given polygon
           */
          isPointInsideWithPreparedPolygon: function isPointInsideWithPreparedPolygon(point, coords) {

            var flgPointInside = false,
                y = this.longitude(point),
                x = this.latitude(point);

            for (var i = 0, j = coords.length - 1; i < coords.length; i++) {

              if (this.longitude(coords[i]) < y && this.longitude(coords[j]) >= y || this.longitude(coords[j]) < y && this.longitude(coords[i]) >= y) {

                flgPointInside ^= y * coords[i].multiple + coords[i].constant < x;
              }

              j = i;
            }

            return flgPointInside;
          },

          /**
          * Shortcut for geolib.isPointInside()
          */
          isInside: function isInside() {
            return this.isPointInside.apply(this, arguments);
          },

          /**
          * Checks whether a point is inside of a circle or not.
          *
          * @param        object      coordinate to check (e.g. {latitude: 0.0, longitude: 0.0})
          * @param        object      coordinate of the circle's center (e.g. {latitude: 0.0, longitude: 0.0})
          * @param        integer     maximum radius in meters
          * @return       bool        true if the coordinate is within the given radius
          */
          isPointInCircle: function isPointInCircle(latlng, center, radius) {
            return this.getDistance(latlng, center) < radius;
          },

          /**
          * Shortcut for geolib.isPointInCircle()
          */
          withinRadius: function withinRadius() {
            return this.isPointInCircle.apply(this, arguments);
          },

          /**
          * Gets rhumb line bearing of two points. Find out about the difference between rhumb line and
          * great circle bearing on Wikipedia. It's quite complicated. Rhumb line should be fine in most cases:
          *
          * http://en.wikipedia.org/wiki/Rhumb_line#General_and_mathematical_description
          *
          * Function heavily based on Doug Vanderweide's great PHP version (licensed under GPL 3.0)
          * http://www.dougv.com/2009/07/13/calculating-the-bearing-and-compass-rose-direction-between-two-latitude-longitude-coordinates-in-php/
          *
          * @param        object      origin coordinate (e.g. {latitude: 0.0, longitude: 0.0})
          * @param        object      destination coordinate
          * @return       integer     calculated bearing
          */
          getRhumbLineBearing: function getRhumbLineBearing(originLL, destLL) {

            // difference of longitude coords
            var diffLon = this.longitude(destLL).toRad() - this.longitude(originLL).toRad();

            // difference latitude coords phi
            var diffPhi = Math.log(Math.tan(this.latitude(destLL).toRad() / 2 + Geolib.PI_DIV4) / Math.tan(this.latitude(originLL).toRad() / 2 + Geolib.PI_DIV4));

            // recalculate diffLon if it is greater than pi
            if (Math.abs(diffLon) > Math.PI) {
              if (diffLon > 0) {
                diffLon = (Geolib.PI_X2 - diffLon) * -1;
              } else {
                diffLon = Geolib.PI_X2 + diffLon;
              }
            }

            //return the angle, normalized
            return (Math.atan2(diffLon, diffPhi).toDeg() + 360) % 360;
          },

          /**
          * Gets great circle bearing of two points. See description of getRhumbLineBearing for more information
          *
          * @param        object      origin coordinate (e.g. {latitude: 0.0, longitude: 0.0})
          * @param        object      destination coordinate
          * @return       integer     calculated bearing
          */
          getBearing: function getBearing(originLL, destLL) {

            destLL['latitude'] = this.latitude(destLL);
            destLL['longitude'] = this.longitude(destLL);
            originLL['latitude'] = this.latitude(originLL);
            originLL['longitude'] = this.longitude(originLL);

            var bearing = (Math.atan2(Math.sin(destLL['longitude'].toRad() - originLL['longitude'].toRad()) * Math.cos(destLL['latitude'].toRad()), Math.cos(originLL['latitude'].toRad()) * Math.sin(destLL['latitude'].toRad()) - Math.sin(originLL['latitude'].toRad()) * Math.cos(destLL['latitude'].toRad()) * Math.cos(destLL['longitude'].toRad() - originLL['longitude'].toRad())).toDeg() + 360) % 360;

            return bearing;
          },

          /**
          * Gets the compass direction from an origin coordinate to a destination coordinate.
          *
          * @param        object      origin coordinate (e.g. {latitude: 0.0, longitude: 0.0})
          * @param        object      destination coordinate
          * @param        string      Bearing mode. Can be either circle or rhumbline
          * @return       object      Returns an object with a rough (NESW) and an exact direction (NNE, NE, ENE, E, ESE, etc).
          */
          getCompassDirection: function getCompassDirection(originLL, destLL, bearingMode) {

            var direction;
            var bearing;

            if (bearingMode == 'circle') {
              // use great circle bearing
              bearing = this.getBearing(originLL, destLL);
            } else {
              // default is rhumb line bearing
              bearing = this.getRhumbLineBearing(originLL, destLL);
            }

            switch (Math.round(bearing / 22.5)) {
              case 1:
                direction = { exact: "NNE", rough: "N" };
                break;
              case 2:
                direction = { exact: "NE", rough: "N" };
                break;
              case 3:
                direction = { exact: "ENE", rough: "E" };
                break;
              case 4:
                direction = { exact: "E", rough: "E" };
                break;
              case 5:
                direction = { exact: "ESE", rough: "E" };
                break;
              case 6:
                direction = { exact: "SE", rough: "E" };
                break;
              case 7:
                direction = { exact: "SSE", rough: "S" };
                break;
              case 8:
                direction = { exact: "S", rough: "S" };
                break;
              case 9:
                direction = { exact: "SSW", rough: "S" };
                break;
              case 10:
                direction = { exact: "SW", rough: "S" };
                break;
              case 11:
                direction = { exact: "WSW", rough: "W" };
                break;
              case 12:
                direction = { exact: "W", rough: "W" };
                break;
              case 13:
                direction = { exact: "WNW", rough: "W" };
                break;
              case 14:
                direction = { exact: "NW", rough: "W" };
                break;
              case 15:
                direction = { exact: "NNW", rough: "N" };
                break;
              default:
                direction = { exact: "N", rough: "N" };
            }

            direction['bearing'] = bearing;
            return direction;
          },

          /**
          * Shortcut for getCompassDirection
          */
          getDirection: function getDirection(originLL, destLL, bearingMode) {
            return this.getCompassDirection.apply(this, arguments);
          },

          /**
          * Sorts an array of coords by distance from a reference coordinate
          *
          * @param        object      reference coordinate e.g. {latitude: 0.0, longitude: 0.0}
          * @param        mixed       array or object with coords [{latitude: 0.0, longitude: 0.0}, {latitude: 123, longitude: 123}, ...]
          * @return       array       ordered array
          */
          orderByDistance: function orderByDistance(latlng, coords) {

            var coordsArray = Object.keys(coords).map(function (idx) {
              var distance = this.getDistance(latlng, coords[idx]);
              var augmentedCoord = Object.create(coords[idx]);
              augmentedCoord.distance = distance;
              augmentedCoord.key = idx;
              return augmentedCoord;
            }, this);

            return coordsArray.sort(function (a, b) {
              return a.distance - b.distance;
            });
          },

          /**
          * Check if a point lies in line created by two other points
          *
          * @param    object    Point to check: {latitude: 123, longitude: 123}
          * @param    object    Start of line {latitude: 123, longitude: 123}
          * @param    object    End of line {latitude: 123, longitude: 123}
          * @return   boolean
          */
          isPointInLine: function isPointInLine(point, start, end) {

            return (this.getDistance(start, point, 1, 3) + this.getDistance(point, end, 1, 3)).toFixed(3) == this.getDistance(start, end, 1, 3);
          },

          /**
          * Check if a point lies within a given distance from a line created by two other points
          *
          * @param    object    Point to check: {latitude: 123, longitude: 123}
          * @param    object    Start of line {latitude: 123, longitude: 123}
          * @param    object    End of line {latitude: 123, longitude: 123}
          * @pararm   float     maximum distance from line
          * @return   boolean
          */
          isPointNearLine: function isPointNearLine(point, start, end, distance) {
            return this.getDistanceFromLine(point, start, end) < distance;
          },

          /**
          * return the minimum distance from a point to a line
          *
          * @param    object    Point away from line
          * @param    object    Start of line {latitude: 123, longitude: 123}
          * @param    object    End of line {latitude: 123, longitude: 123}
          * @return   float     distance from point to line
          */
          getDistanceFromLine: function getDistanceFromLine(point, start, end) {
            var d1 = this.getDistance(start, point, 1, 3);
            var d2 = this.getDistance(point, end, 1, 3);
            var d3 = this.getDistance(start, end, 1, 3);
            var distance = 0;

            // alpha is the angle between the line from start to point, and from start to end //
            var alpha = Math.acos((d1 * d1 + d3 * d3 - d2 * d2) / (2 * d1 * d3));
            // beta is the angle between the line from end to point and from end to start //
            var beta = Math.acos((d2 * d2 + d3 * d3 - d1 * d1) / (2 * d2 * d3));

            // if the angle is greater than 90 degrees, then the minimum distance is the
            // line from the start to the point //
            if (alpha > Math.PI / 2) {
              distance = d1;
            }
            // same for the beta //
            else if (beta > Math.PI / 2) {
                distance = d2;
              }
              // otherwise the minimum distance is achieved through a line perpendular to the start-end line,
              // which goes from the start-end line to the point //
              else {
                  distance = Math.sin(alpha) * d1;
                }

            return distance;
          },

          /**
          * Finds the nearest coordinate to a reference coordinate
          *
          * @param        object      reference coordinate e.g. {latitude: 0.0, longitude: 0.0}
          * @param        mixed       array or object with coords [{latitude: 0.0, longitude: 0.0}, {latitude: 123, longitude: 123}, ...]
          * @return       array       ordered array
          */
          findNearest: function findNearest(latlng, coords, offset, limit) {

            offset = offset || 0;
            limit = limit || 1;
            var ordered = this.orderByDistance(latlng, coords);

            if (limit === 1) {
              return ordered[offset];
            } else {
              return ordered.splice(offset, limit);
            }
          },

          /**
          * Calculates the length of a given path
          *
          * @param        mixed       array or object with coords [{latitude: 0.0, longitude: 0.0}, {latitude: 123, longitude: 123}, ...]
          * @return       integer     length of the path (in meters)
          */
          getPathLength: function getPathLength(coords) {

            var dist = 0;
            var last;

            for (var i = 0, l = coords.length; i < l; ++i) {
              if (last) {
                //console.log(coords[i], last, this.getDistance(coords[i], last));
                dist += this.getDistance(this.coords(coords[i]), last);
              }
              last = this.coords(coords[i]);
            }

            return dist;
          },

          /**
          * Calculates the speed between to points within a given time span.
          *
          * @param        object      coords with javascript timestamp {latitude: 0.0, longitude: 0.0, time: 1360231200880}
          * @param        object      coords with javascript timestamp {latitude: 0.0, longitude: 0.0, time: 1360245600460}
          * @param        object      options (currently "unit" is the only option. Default: km(h));
          * @return       float       speed in unit per hour
          */
          getSpeed: function getSpeed(start, end, options) {

            var unit = options && options.unit || 'km';

            if (unit == 'mph') {
              unit = 'mi';
            } else if (unit == 'kmh') {
              unit = 'km';
            }

            var distance = geolib.getDistance(start, end);
            var time = end.time * 1 / 1000 - start.time * 1 / 1000;
            var mPerHr = distance / time * 3600;
            var speed = Math.round(mPerHr * this.measures[unit] * 10000) / 10000;
            return speed;
          },

          /**
           * Computes the destination point given an initial point, a distance
           * and a bearing
           *
           * see http://www.movable-type.co.uk/scripts/latlong.html for the original code
           *
           * @param        object     start coordinate (e.g. {latitude: 0.0, longitude: 0.0})
           * @param        float      longitude of the inital point in degree
           * @param        float      distance to go from the inital point in meter
           * @param        float      bearing in degree of the direction to go, e.g. 0 = north, 180 = south
           * @param        float      optional (in meter), defaults to mean radius of the earth
           * @return       object     {latitude: destLat (in degree), longitude: destLng (in degree)}
           */
          computeDestinationPoint: function computeDestinationPoint(start, distance, bearing, radius) {

            var lat = this.latitude(start);
            var lng = this.longitude(start);

            radius = typeof radius === 'undefined' ? this.radius : Number(radius);

            var δ = Number(distance) / radius; // angular distance in radians
            var θ = Number(bearing).toRad();

            var φ1 = Number(lat).toRad();
            var λ1 = Number(lng).toRad();

            var φ2 = Math.asin(Math.sin(φ1) * Math.cos(δ) + Math.cos(φ1) * Math.sin(δ) * Math.cos(θ));
            var λ2 = λ1 + Math.atan2(Math.sin(θ) * Math.sin(δ) * Math.cos(φ1), Math.cos(δ) - Math.sin(φ1) * Math.sin(φ2));
            λ2 = (λ2 + 3 * Math.PI) % (2 * Math.PI) - Math.PI; // normalise to -180..+180°

            return {
              latitude: φ2.toDeg(),
              longitude: λ2.toDeg()
            };
          },

          /**
          * Converts a distance from meters to km, mm, cm, mi, ft, in or yd
          *
          * @param        string      Format to be converted in
          * @param        float       Distance in meters
          * @param        float       Decimal places for rounding (default: 4)
          * @return       float       Converted distance
          */
          convertUnit: function convertUnit(unit, distance, round) {

            if (distance === 0) {

              return 0;
            } else if (typeof distance === 'undefined') {

              if (this.distance === null) {
                throw new Error('No distance was given');
              } else if (this.distance === 0) {
                return 0;
              } else {
                distance = this.distance;
              }
            }

            unit = unit || 'm';
            round = null == round ? 4 : round;

            if (typeof this.measures[unit] !== 'undefined') {
              return this.round(distance * this.measures[unit], round);
            } else {
              throw new Error('Unknown unit for conversion.');
            }
          },

          /**
          * Checks if a value is in decimal format or, if neccessary, converts to decimal
          *
          * @param        mixed       Value(s) to be checked/converted (array of latlng objects, latlng object, sexagesimal string, float)
          * @return       float       Input data in decimal format
          */
          useDecimal: function useDecimal(value) {

            if (Object.prototype.toString.call(value) === '[object Array]') {

              var geolib = this;

              value = value.map(function (val) {

                //if(!isNaN(parseFloat(val))) {
                if (geolib.isDecimal(val)) {

                  return geolib.useDecimal(val);
                } else if ((typeof val === "undefined" ? "undefined" : _typeof2(val)) == 'object') {

                  if (geolib.validate(val)) {

                    return geolib.coords(val);
                  } else {

                    for (var prop in val) {
                      val[prop] = geolib.useDecimal(val[prop]);
                    }

                    return val;
                  }
                } else if (geolib.isSexagesimal(val)) {

                  return geolib.sexagesimal2decimal(val);
                } else {

                  return val;
                }
              });

              return value;
            } else if ((typeof value === "undefined" ? "undefined" : _typeof2(value)) === 'object' && this.validate(value)) {

              return this.coords(value);
            } else if ((typeof value === "undefined" ? "undefined" : _typeof2(value)) === 'object') {

              for (var prop in value) {
                value[prop] = this.useDecimal(value[prop]);
              }

              return value;
            }

            if (this.isDecimal(value)) {

              return parseFloat(value);
            } else if (this.isSexagesimal(value) === true) {

              return parseFloat(this.sexagesimal2decimal(value));
            }

            throw new Error('Unknown format.');
          },

          /**
          * Converts a decimal coordinate value to sexagesimal format
          *
          * @param        float       decimal
          * @return       string      Sexagesimal value (XX° YY' ZZ")
          */
          decimal2sexagesimal: function decimal2sexagesimal(dec) {

            if (dec in this.sexagesimal) {
              return this.sexagesimal[dec];
            }

            var tmp = dec.toString().split('.');

            var deg = Math.abs(tmp[0]);
            var min = ('0.' + (tmp[1] || 0)) * 60;
            var sec = min.toString().split('.');

            min = Math.floor(min);
            sec = (('0.' + (sec[1] || 0)) * 60).toFixed(2);

            this.sexagesimal[dec] = deg + '° ' + min + "' " + sec + '"';

            return this.sexagesimal[dec];
          },

          /**
          * Converts a sexagesimal coordinate to decimal format
          *
          * @param        float       Sexagesimal coordinate
          * @return       string      Decimal value (XX.XXXXXXXX)
          */
          sexagesimal2decimal: function sexagesimal2decimal(sexagesimal) {

            if (sexagesimal in this.decimal) {
              return this.decimal[sexagesimal];
            }

            var regEx = new RegExp(this.sexagesimalPattern);
            var data = regEx.exec(sexagesimal);
            var min = 0,
                sec = 0;

            if (data) {
              min = parseFloat(data[2] / 60);
              sec = parseFloat(data[4] / 3600) || 0;
            }

            var dec = (parseFloat(data[1]) + min + sec).toFixed(8);
            //var   dec = ((parseFloat(data[1]) + min + sec));

            // South and West are negative decimals
            dec = data[7] == 'S' || data[7] == 'W' ? parseFloat(-dec) : parseFloat(dec);
            //dec = (data[7] == 'S' || data[7] == 'W') ? -dec : dec;

            this.decimal[sexagesimal] = dec;

            return dec;
          },

          /**
          * Checks if a value is in decimal format
          *
          * @param        string      Value to be checked
          * @return       bool        True if in sexagesimal format
          */
          isDecimal: function isDecimal(value) {

            value = value.toString().replace(/\s*/, '');

            // looks silly but works as expected
            // checks if value is in decimal format
            return !isNaN(parseFloat(value)) && parseFloat(value) == value;
          },

          /**
          * Checks if a value is in sexagesimal format
          *
          * @param        string      Value to be checked
          * @return       bool        True if in sexagesimal format
          */
          isSexagesimal: function isSexagesimal(value) {

            value = value.toString().replace(/\s*/, '');

            return this.sexagesimalPattern.test(value);
          },

          round: function round(value, n) {
            var decPlace = Math.pow(10, n);
            return Math.round(value * decPlace) / decPlace;
          }

        });

        // Node module
        if (typeof module !== 'undefined' && typeof module.exports !== 'undefined') {

          module.exports = geolib;

          // react native
          if ((typeof global === "undefined" ? "undefined" : _typeof2(global)) === 'object') {
            global.geolib = geolib;
          }

          // AMD module
        } else if (typeof define === "function" && define.amd) {

          define("geolib", [], function () {
            return geolib;
          });

          // we're in a browser
        } else {

          global.geolib = geolib;
        }
      })(this);
    }, {}], 22: [function (require, module, exports) {
      'use strict';

      Object.defineProperty(exports, '__esModule', { value: true });

      var _typeof = typeof Symbol === "function" && _typeof2(Symbol.iterator) === "symbol" ? function (obj) {
        return typeof obj === "undefined" ? "undefined" : _typeof2(obj);
      } : function (obj) {
        return obj && typeof Symbol === "function" && obj.constructor === Symbol && obj !== Symbol.prototype ? "symbol" : typeof obj === "undefined" ? "undefined" : _typeof2(obj);
      };

      var asyncGenerator = function () {
        function AwaitValue(value) {
          this.value = value;
        }

        function AsyncGenerator(gen) {
          var front, back;

          function send(key, arg) {
            return new Promise(function (resolve, reject) {
              var request = {
                key: key,
                arg: arg,
                resolve: resolve,
                reject: reject,
                next: null
              };

              if (back) {
                back = back.next = request;
              } else {
                front = back = request;
                resume(key, arg);
              }
            });
          }

          function resume(key, arg) {
            try {
              var result = gen[key](arg);
              var value = result.value;

              if (value instanceof AwaitValue) {
                Promise.resolve(value.value).then(function (arg) {
                  resume("next", arg);
                }, function (arg) {
                  resume("throw", arg);
                });
              } else {
                settle(result.done ? "return" : "normal", result.value);
              }
            } catch (err) {
              settle("throw", err);
            }
          }

          function settle(type, value) {
            switch (type) {
              case "return":
                front.resolve({
                  value: value,
                  done: true
                });
                break;

              case "throw":
                front.reject(value);
                break;

              default:
                front.resolve({
                  value: value,
                  done: false
                });
                break;
            }

            front = front.next;

            if (front) {
              resume(front.key, front.arg);
            } else {
              back = null;
            }
          }

          this._invoke = send;

          if (typeof gen.return !== "function") {
            this.return = undefined;
          }
        }

        if (typeof Symbol === "function" && Symbol.asyncIterator) {
          AsyncGenerator.prototype[Symbol.asyncIterator] = function () {
            return this;
          };
        }

        AsyncGenerator.prototype.next = function (arg) {
          return this._invoke("next", arg);
        };

        AsyncGenerator.prototype.throw = function (arg) {
          return this._invoke("throw", arg);
        };

        AsyncGenerator.prototype.return = function (arg) {
          return this._invoke("return", arg);
        };

        return {
          wrap: function wrap(fn) {
            return function () {
              return new AsyncGenerator(fn.apply(this, arguments));
            };
          },
          await: function _await(value) {
            return new AwaitValue(value);
          }
        };
      }();

      var classCallCheck = function classCallCheck(instance, Constructor) {
        if (!(instance instanceof Constructor)) {
          throw new TypeError("Cannot call a class as a function");
        }
      };

      var createClass = function () {
        function defineProperties(target, props) {
          for (var i = 0; i < props.length; i++) {
            var descriptor = props[i];
            descriptor.enumerable = descriptor.enumerable || false;
            descriptor.configurable = true;
            if ("value" in descriptor) descriptor.writable = true;
            Object.defineProperty(target, descriptor.key, descriptor);
          }
        }

        return function (Constructor, protoProps, staticProps) {
          if (protoProps) defineProperties(Constructor.prototype, protoProps);
          if (staticProps) defineProperties(Constructor, staticProps);
          return Constructor;
        };
      }();

      var defineProperty = function defineProperty(obj, key, value) {
        if (key in obj) {
          Object.defineProperty(obj, key, {
            value: value,
            enumerable: true,
            configurable: true,
            writable: true
          });
        } else {
          obj[key] = value;
        }

        return obj;
      };

      var inherits = function inherits(subClass, superClass) {
        if (typeof superClass !== "function" && superClass !== null) {
          throw new TypeError("Super expression must either be null or a function, not " + (typeof superClass === "undefined" ? "undefined" : _typeof2(superClass)));
        }

        subClass.prototype = Object.create(superClass && superClass.prototype, {
          constructor: {
            value: subClass,
            enumerable: false,
            writable: true,
            configurable: true
          }
        });
        if (superClass) Object.setPrototypeOf ? Object.setPrototypeOf(subClass, superClass) : subClass.__proto__ = superClass;
      };

      var possibleConstructorReturn = function possibleConstructorReturn(self, call) {
        if (!self) {
          throw new ReferenceError("this hasn't been initialised - super() hasn't been called");
        }

        return call && ((typeof call === "undefined" ? "undefined" : _typeof2(call)) === "object" || typeof call === "function") ? call : self;
      };

      var slicedToArray = function () {
        function sliceIterator(arr, i) {
          var _arr = [];
          var _n = true;
          var _d = false;
          var _e = undefined;

          try {
            for (var _i = arr[Symbol.iterator](), _s; !(_n = (_s = _i.next()).done); _n = true) {
              _arr.push(_s.value);

              if (i && _arr.length === i) break;
            }
          } catch (err) {
            _d = true;
            _e = err;
          } finally {
            try {
              if (!_n && _i["return"]) _i["return"]();
            } finally {
              if (_d) throw _e;
            }
          }

          return _arr;
        }

        return function (arr, i) {
          if (Array.isArray(arr)) {
            return arr;
          } else if (Symbol.iterator in Object(arr)) {
            return sliceIterator(arr, i);
          } else {
            throw new TypeError("Invalid attempt to destructure non-iterable instance");
          }
        };
      }();

      var toConsumableArray = function toConsumableArray(arr) {
        if (Array.isArray(arr)) {
          for (var i = 0, arr2 = Array(arr.length); i < arr.length; i++) {
            arr2[i] = arr[i];
          }return arr2;
        } else {
          return Array.from(arr);
        }
      };

      // these aren't really private, but nor are they really useful to document

      /**
       * @private
       */
      var LuxonError = function (_Error) {
        inherits(LuxonError, _Error);

        function LuxonError() {
          classCallCheck(this, LuxonError);
          return possibleConstructorReturn(this, (LuxonError.__proto__ || Object.getPrototypeOf(LuxonError)).apply(this, arguments));
        }

        return LuxonError;
      }(Error);

      /**
       * @private
       */

      var InvalidDateTimeError = function (_LuxonError) {
        inherits(InvalidDateTimeError, _LuxonError);

        function InvalidDateTimeError(reason) {
          classCallCheck(this, InvalidDateTimeError);
          return possibleConstructorReturn(this, (InvalidDateTimeError.__proto__ || Object.getPrototypeOf(InvalidDateTimeError)).call(this, 'Invalid DateTime: ' + reason));
        }

        return InvalidDateTimeError;
      }(LuxonError);

      /**
       * @private
       */
      var InvalidIntervalError = function (_LuxonError2) {
        inherits(InvalidIntervalError, _LuxonError2);

        function InvalidIntervalError(reason) {
          classCallCheck(this, InvalidIntervalError);
          return possibleConstructorReturn(this, (InvalidIntervalError.__proto__ || Object.getPrototypeOf(InvalidIntervalError)).call(this, 'Invalid Interval: ' + reason));
        }

        return InvalidIntervalError;
      }(LuxonError);

      /**
       * @private
       */
      var InvalidDurationError = function (_LuxonError3) {
        inherits(InvalidDurationError, _LuxonError3);

        function InvalidDurationError(reason) {
          classCallCheck(this, InvalidDurationError);
          return possibleConstructorReturn(this, (InvalidDurationError.__proto__ || Object.getPrototypeOf(InvalidDurationError)).call(this, 'Invalid Duration: ' + reason));
        }

        return InvalidDurationError;
      }(LuxonError);

      /**
       * @private
       */
      var ConflictingSpecificationError = function (_LuxonError4) {
        inherits(ConflictingSpecificationError, _LuxonError4);

        function ConflictingSpecificationError() {
          classCallCheck(this, ConflictingSpecificationError);
          return possibleConstructorReturn(this, (ConflictingSpecificationError.__proto__ || Object.getPrototypeOf(ConflictingSpecificationError)).apply(this, arguments));
        }

        return ConflictingSpecificationError;
      }(LuxonError);

      /**
       * @private
       */
      var InvalidUnitError = function (_LuxonError5) {
        inherits(InvalidUnitError, _LuxonError5);

        function InvalidUnitError(unit) {
          classCallCheck(this, InvalidUnitError);
          return possibleConstructorReturn(this, (InvalidUnitError.__proto__ || Object.getPrototypeOf(InvalidUnitError)).call(this, 'Invalid unit ' + unit));
        }

        return InvalidUnitError;
      }(LuxonError);

      /**
       * @private
       */
      var InvalidArgumentError = function (_LuxonError6) {
        inherits(InvalidArgumentError, _LuxonError6);

        function InvalidArgumentError() {
          classCallCheck(this, InvalidArgumentError);
          return possibleConstructorReturn(this, (InvalidArgumentError.__proto__ || Object.getPrototypeOf(InvalidArgumentError)).apply(this, arguments));
        }

        return InvalidArgumentError;
      }(LuxonError);

      /**
       * @private
       */
      var ZoneIsAbstractError = function (_LuxonError7) {
        inherits(ZoneIsAbstractError, _LuxonError7);

        function ZoneIsAbstractError() {
          classCallCheck(this, ZoneIsAbstractError);
          return possibleConstructorReturn(this, (ZoneIsAbstractError.__proto__ || Object.getPrototypeOf(ZoneIsAbstractError)).call(this, 'Zone is an abstract class'));
        }

        return ZoneIsAbstractError;
      }(LuxonError);

      /* eslint no-unused-vars: "off" */
      /**
       * @interface
      */
      var Zone = function () {
        function Zone() {
          classCallCheck(this, Zone);
        }

        createClass(Zone, [{
          key: 'offset',

          /**
           * Return the offset in minutes for this zone at the specified timestamp.
           * @abstract
           * @param {number} ts - Epoch milliseconds for which to compute the offset
           * @return {number}
           */
          value: function offset(ts) {
            throw new ZoneIsAbstractError();
          }

          /**
           * Return whether this Zone is equal to another zoner
           * @abstract
           * @param {Zone} otherZone - the zone to compare
           * @return {boolean}
           */

        }, {
          key: 'equals',
          value: function equals(otherZone) {
            throw new ZoneIsAbstractError();
          }

          /**
           * Return whether this Zone is valid.
           * @abstract
           * @return {boolean}
           */

        }, {
          key: 'type',

          /**
           * The type of zone
           * @abstract
           * @return {string}
           */
          get: function get$$1() {
            throw new ZoneIsAbstractError();
          }

          /**
           * The name of this zone.
           * @abstract
           * @return {string}
           */

        }, {
          key: 'name',
          get: function get$$1() {
            throw new ZoneIsAbstractError();
          }

          /**
           * Returns whether the offset is known to be fixed for the whole year.
           * @abstract
           * @return {boolean}
           */

        }, {
          key: 'universal',
          get: function get$$1() {
            throw new ZoneIsAbstractError();
          }

          /**
           * Returns the offset's common name (such as EST) at the specified timestamp
           * @abstract
           * @param {number} ts - Epoch milliseconds for which to get the name
           * @param {Object} opts - Options to affect the format
           * @param {string} opts.format - What style of offset to return. Accepts 'long' or 'short'.
           * @param {string} opts.localeCode - What locale to return the offset name in. Defaults to us-en
           * @return {string}
           */

        }, {
          key: 'isValid',
          get: function get$$1() {
            throw new ZoneIsAbstractError();
          }
        }], [{
          key: 'offsetName',
          value: function offsetName(ts, opts) {
            throw new ZoneIsAbstractError();
          }
        }]);
        return Zone;
      }();

      var singleton = null;

      /**
       * @private
       */

      var LocalZone = function (_Zone) {
        inherits(LocalZone, _Zone);

        function LocalZone() {
          classCallCheck(this, LocalZone);
          return possibleConstructorReturn(this, (LocalZone.__proto__ || Object.getPrototypeOf(LocalZone)).apply(this, arguments));
        }

        createClass(LocalZone, [{
          key: 'offsetName',
          value: function offsetName(ts, _ref) {
            var format = _ref.format,
                locale = _ref.locale;

            return Util.parseZoneInfo(ts, format, locale);
          }
        }, {
          key: 'offset',
          value: function offset(ts) {
            return -new Date(ts).getTimezoneOffset();
          }
        }, {
          key: 'equals',
          value: function equals(otherZone) {
            return otherZone.type === 'local';
          }
        }, {
          key: 'type',
          get: function get$$1() {
            return 'local';
          }
        }, {
          key: 'name',
          get: function get$$1() {
            if (Util.hasIntl()) {
              return new Intl.DateTimeFormat().resolvedOptions().timeZone;
            } else return 'local';
          }
        }, {
          key: 'universal',
          get: function get$$1() {
            return false;
          }
        }, {
          key: 'isValid',
          get: function get$$1() {
            return true;
          }
        }], [{
          key: 'instance',
          get: function get$$1() {
            if (singleton === null) {
              singleton = new LocalZone();
            }
            return singleton;
          }
        }]);
        return LocalZone;
      }(Zone);

      var typeToPos = {
        year: 0,
        month: 1,
        day: 2,
        hour: 3,
        minute: 4,
        second: 5
      };

      function hackyOffset(dtf, date) {
        var formatted = dtf.format(date).replace(/\u200E/g, ''),
            parsed = /(\d+)\/(\d+)\/(\d+),? (\d+):(\d+):(\d+)/.exec(formatted),
            _parsed = slicedToArray(parsed, 7),
            fMonth = _parsed[1],
            fDay = _parsed[2],
            fYear = _parsed[3],
            fHour = _parsed[4],
            fMinute = _parsed[5],
            fSecond = _parsed[6];

        return [fYear, fMonth, fDay, fHour, fMinute, fSecond];
      }

      function partsOffset(dtf, date) {
        var formatted = dtf.formatToParts(date),
            filled = [];
        for (var i = 0; i < formatted.length; i++) {
          var _formatted$i = formatted[i],
              type = _formatted$i.type,
              value = _formatted$i.value,
              pos = typeToPos[type];

          if (!Util.isUndefined(pos)) {
            filled[pos] = parseInt(value, 10);
          }
        }
        return filled;
      }

      function isValid(zone) {
        try {
          new Intl.DateTimeFormat('en-US', { timeZone: zone }).format();
          return true;
        } catch (e) {
          return false;
        }
      }

      /**
       * @private
       */

      var IANAZone = function (_Zone) {
        inherits(IANAZone, _Zone);
        createClass(IANAZone, null, [{
          key: 'isValidSpecier',
          value: function isValidSpecier(s) {
            return s && s.match(/[a-z_]{1,256}\/[a-z_]{1,256}/i);
          }
        }]);

        function IANAZone(name) {
          classCallCheck(this, IANAZone);

          var _this = possibleConstructorReturn(this, (IANAZone.__proto__ || Object.getPrototypeOf(IANAZone)).call(this));

          _this.zoneName = name;
          _this.valid = isValid(name);
          return _this;
        }

        createClass(IANAZone, [{
          key: 'offsetName',
          value: function offsetName(ts, _ref) {
            var format = _ref.format,
                locale = _ref.locale;

            return Util.parseZoneInfo(ts, format, locale, this.zoneName);
          }
        }, {
          key: 'offset',
          value: function offset(ts) {
            var date = new Date(ts),
                dtf = new Intl.DateTimeFormat('en-US', {
              hour12: false,
              timeZone: this.zoneName,
              year: 'numeric',
              month: '2-digit',
              day: '2-digit',
              hour: '2-digit',
              minute: '2-digit',
              second: '2-digit'
            }),
                _ref2 = dtf.formatToParts ? partsOffset(dtf, date) : hackyOffset(dtf, date),
                _ref3 = slicedToArray(_ref2, 6),
                fYear = _ref3[0],
                fMonth = _ref3[1],
                fDay = _ref3[2],
                fHour = _ref3[3],
                fMinute = _ref3[4],
                fSecond = _ref3[5],
                asUTC = Date.UTC(fYear, fMonth - 1, fDay, fHour, fMinute, fSecond);

            var asTS = date.valueOf();
            asTS -= asTS % 1000;
            return (asUTC - asTS) / (60 * 1000);
          }
        }, {
          key: 'equals',
          value: function equals(otherZone) {
            return otherZone.type === 'iana' && otherZone.zoneName === this.zoneName;
          }
        }, {
          key: 'type',
          get: function get$$1() {
            return 'iana';
          }
        }, {
          key: 'name',
          get: function get$$1() {
            return this.zoneName;
          }
        }, {
          key: 'universal',
          get: function get$$1() {
            return false;
          }
        }, {
          key: 'isValid',
          get: function get$$1() {
            return this.valid;
          }
        }]);
        return IANAZone;
      }(Zone);

      var singleton$1 = null;

      function hoursMinutesOffset(z) {
        var hours = Math.trunc(z.fixed / 60),
            minutes = Math.abs(z.fixed % 60),
            sign = hours > 0 ? '+' : '-',
            base = sign + Math.abs(hours);
        return minutes > 0 ? base + ':' + Util.padStart(minutes, 2) : base;
      }

      /**
       * @private
       */

      var FixedOffsetZone = function (_Zone) {
        inherits(FixedOffsetZone, _Zone);
        createClass(FixedOffsetZone, null, [{
          key: 'instance',
          value: function instance(offset) {
            return offset === 0 ? FixedOffsetZone.utcInstance : new FixedOffsetZone(offset);
          }
        }, {
          key: 'parseSpecifier',
          value: function parseSpecifier(s) {
            if (s) {
              var r = s.match(/^utc(?:([+-]\d{1,2})(?::(\d{2}))?)?$/i);
              if (r) {
                return new FixedOffsetZone(Util.signedOffset(r[1], r[2]));
              }
            }
            return null;
          }
        }, {
          key: 'utcInstance',
          get: function get$$1() {
            if (singleton$1 === null) {
              singleton$1 = new FixedOffsetZone(0);
            }
            return singleton$1;
          }
        }]);

        function FixedOffsetZone(offset) {
          classCallCheck(this, FixedOffsetZone);

          var _this = possibleConstructorReturn(this, (FixedOffsetZone.__proto__ || Object.getPrototypeOf(FixedOffsetZone)).call(this));

          _this.fixed = offset;
          return _this;
        }

        createClass(FixedOffsetZone, [{
          key: 'offsetName',
          value: function offsetName() {
            return this.name;
          }
        }, {
          key: 'offset',
          value: function offset() {
            return this.fixed;
          }
        }, {
          key: 'equals',
          value: function equals(otherZone) {
            return otherZone.type === 'fixed' && otherZone.fixed === this.fixed;
          }
        }, {
          key: 'type',
          get: function get$$1() {
            return 'fixed';
          }
        }, {
          key: 'name',
          get: function get$$1() {
            return this.fixed === 0 ? 'UTC' : 'UTC' + hoursMinutesOffset(this);
          }
        }, {
          key: 'universal',
          get: function get$$1() {
            return true;
          }
        }, {
          key: 'isValid',
          get: function get$$1() {
            return true;
          }
        }]);
        return FixedOffsetZone;
      }(Zone);

      /**
       * @private
       */

      var Formats = function Formats() {
        classCallCheck(this, Formats);
      };

      Formats.DATE_SHORT = {
        year: 'numeric',
        month: 'numeric',
        day: 'numeric'
      };

      Formats.DATE_MED = {
        year: 'numeric',
        month: 'short',
        day: 'numeric'
      };

      Formats.DATE_FULL = {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
      };

      Formats.DATE_HUGE = {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        weekday: 'long'
      };

      Formats.TIME_SIMPLE = {
        hour: 'numeric',
        minute: '2-digit'
      };

      Formats.TIME_WITH_SECONDS = {
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit'
      };

      Formats.TIME_WITH_SHORT_OFFSET = {
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit',
        timeZoneName: 'short'
      };

      Formats.TIME_WITH_LONG_OFFSET = {
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit',
        timeZoneName: 'long'
      };

      Formats.TIME_24_SIMPLE = {
        hour: 'numeric',
        minute: '2-digit',
        hour12: false
      };

      /**
       * {@link toLocaleString}; format like '09:30:23', always 24-hour.
       */
      Formats.TIME_24_WITH_SECONDS = {
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit',
        hour12: false
      };

      /**
       * {@link toLocaleString}; format like '09:30:23 EDT', always 24-hour.
       */
      Formats.TIME_24_WITH_SHORT_OFFSET = {
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit',
        hour12: false,
        timeZoneName: 'short'
      };

      /**
       * {@link toLocaleString}; format like '09:30:23 Eastern Daylight Time', always 24-hour.
       */
      Formats.TIME_24_WITH_LONG_OFFSET = {
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit',
        hour12: false,
        timeZoneName: 'long'
      };

      /**
       * {@link toLocaleString}; format like '10/14/1983, 9:30 AM'. Only 12-hour if the locale is.
       */
      Formats.DATETIME_SHORT = {
        year: 'numeric',
        month: 'numeric',
        day: 'numeric',
        hour: 'numeric',
        minute: '2-digit'
      };

      /**
       * {@link toLocaleString}; format like '10/14/1983, 9:30:33 AM'. Only 12-hour if the locale is.
       */
      Formats.DATETIME_SHORT_WITH_SECONDS = {
        year: 'numeric',
        month: 'numeric',
        day: 'numeric',
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit'
      };

      Formats.DATETIME_MED = {
        year: 'numeric',
        month: 'short',
        day: 'numeric',
        hour: 'numeric',
        minute: '2-digit'
      };

      Formats.DATETIME_MED_WITH_SECONDS = {
        year: 'numeric',
        month: 'short',
        day: 'numeric',
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit'
      };

      Formats.DATETIME_FULL = {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        hour: 'numeric',
        minute: '2-digit',
        timeZoneName: 'short'
      };

      Formats.DATETIME_FULL_WITH_SECONDS = {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit',
        timeZoneName: 'short'
      };

      Formats.DATETIME_HUGE = {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        weekday: 'long',
        hour: 'numeric',
        minute: '2-digit',
        timeZoneName: 'long'
      };

      Formats.DATETIME_HUGE_WITH_SECONDS = {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        weekday: 'long',
        hour: 'numeric',
        minute: '2-digit',
        second: '2-digit',
        timeZoneName: 'long'
      };

      function stringify(obj) {
        return JSON.stringify(obj, Object.keys(obj).sort());
      }

      /**
       * @private
       */

      var English = function () {
        function English() {
          classCallCheck(this, English);
        }

        createClass(English, null, [{
          key: 'months',
          value: function months(length) {
            switch (length) {
              case 'narrow':
                return English.monthsNarrow;
              case 'short':
                return English.monthsShort;
              case 'long':
                return English.monthsLong;
              case 'numeric':
                return ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'];
              case '2-digit':
                return ['01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12'];
              default:
                return null;
            }
          }
        }, {
          key: 'weekdays',
          value: function weekdays(length) {
            switch (length) {
              case 'narrow':
                return English.weekdaysNarrow;
              case 'short':
                return English.weekdaysShort;
              case 'long':
                return English.weekdaysLong;
              case 'numeric':
                return ['1', '2', '3', '4', '5', '6', '7'];
              default:
                return null;
            }
          }
        }, {
          key: 'eras',
          value: function eras(length) {
            switch (length) {
              case 'narrow':
                return English.erasNarrow;
              case 'short':
                return English.erasShort;
              case 'long':
                return English.erasLong;
              default:
                return null;
            }
          }
        }, {
          key: 'meridiemForDateTime',
          value: function meridiemForDateTime(dt) {
            return English.meridiems[dt.hour < 12 ? 0 : 1];
          }
        }, {
          key: 'weekdayForDateTime',
          value: function weekdayForDateTime(dt, length) {
            return English.weekdays(length)[dt.weekday - 1];
          }
        }, {
          key: 'monthForDateTime',
          value: function monthForDateTime(dt, length) {
            return English.months(length)[dt.month - 1];
          }
        }, {
          key: 'eraForDateTime',
          value: function eraForDateTime(dt, length) {
            return English.eras(length)[dt.year < 0 ? 0 : 1];
          }
        }, {
          key: 'formatString',
          value: function formatString(knownFormat) {
            // these all have the offsets removed because we don't have access to them
            // without all the intl stuff this is backfilling
            var filtered = Util.pick(knownFormat, ['weekday', 'era', 'year', 'month', 'day', 'hour', 'minute', 'second', 'timeZoneName', 'hour12']),
                key = stringify(filtered),
                dateTimeHuge = 'EEEE, LLLL d, yyyy, h:mm a';
            switch (key) {
              case stringify(Formats.DATE_SHORT):
                return 'M/d/yyyy';
              case stringify(Formats.DATE_MED):
                return 'LLL d, yyyy';
              case stringify(Formats.DATE_FULL):
                return 'LLLL d, yyyy';
              case stringify(Formats.DATE_HUGE):
                return 'EEEE, LLLL d, yyyy';
              case stringify(Formats.TIME_SIMPLE):
                return 'h:mm a';
              case stringify(Formats.TIME_WITH_SECONDS):
                return 'h:mm:ss a';
              case stringify(Formats.TIME_WITH_SHORT_OFFSET):
                return 'h:mm a';
              case stringify(Formats.TIME_WITH_LONG_OFFSET):
                return 'h:mm a';
              case stringify(Formats.TIME_24_SIMPLE):
                return 'HH:mm';
              case stringify(Formats.TIME_24_WITH_SECONDS):
                return 'HH:mm:ss';
              case stringify(Formats.TIME_24_WITH_SHORT_OFFSET):
                return 'HH:mm';
              case stringify(Formats.TIME_24_WITH_LONG_OFFSET):
                return 'HH:mm';
              case stringify(Formats.DATETIME_SHORT):
                return 'M/d/yyyy, h:mm a';
              case stringify(Formats.DATETIME_MED):
                return 'LLL d, yyyy, h:mm a';
              case stringify(Formats.DATETIME_FULL):
                return 'LLLL d, yyyy, h:mm a';
              case stringify(Formats.DATETIME_HUGE):
                return dateTimeHuge;
              case stringify(Formats.DATETIME_SHORT_WITH_SECONDS):
                return 'M/d/yyyy, h:mm:ss a';
              case stringify(Formats.DATETIME_MED_WITH_SECONDS):
                return 'LLL d, yyyy, h:mm:ss a';
              case stringify(Formats.DATETIME_FULL_WITH_SECONDS):
                return 'LLLL d, yyyy, h:mm:ss a';
              case stringify(Formats.DATETIME_HUGE_WITH_SECONDS):
                return 'EEEE, LLLL d, yyyy, h:mm:ss a';
              default:
                return dateTimeHuge;
            }
          }
        }, {
          key: 'monthsLong',
          get: function get$$1() {
            return ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
          }
        }, {
          key: 'monthsShort',
          get: function get$$1() {
            return ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
          }
        }, {
          key: 'monthsNarrow',
          get: function get$$1() {
            return ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
          }
        }, {
          key: 'weekdaysLong',
          get: function get$$1() {
            return ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
          }
        }, {
          key: 'weekdaysShort',
          get: function get$$1() {
            return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          }
        }, {
          key: 'weekdaysNarrow',
          get: function get$$1() {
            return ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
          }
        }, {
          key: 'meridiems',
          get: function get$$1() {
            return ['AM', 'PM'];
          }
        }, {
          key: 'erasLong',
          get: function get$$1() {
            return ['Before Christ', 'Anno Domini'];
          }
        }, {
          key: 'erasShort',
          get: function get$$1() {
            return ['BC', 'AD'];
          }
        }, {
          key: 'erasNarrow',
          get: function get$$1() {
            return ['B', 'A'];
          }
        }]);
        return English;
      }();

      function stringifyTokens(splits, tokenToString) {
        var s = '';
        var _iteratorNormalCompletion = true;
        var _didIteratorError = false;
        var _iteratorError = undefined;

        try {
          for (var _iterator = splits[Symbol.iterator](), _step; !(_iteratorNormalCompletion = (_step = _iterator.next()).done); _iteratorNormalCompletion = true) {
            var token = _step.value;

            if (token.literal) {
              s += token.val;
            } else {
              s += tokenToString(token.val);
            }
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

        return s;
      }

      var tokenToObject = {
        D: Formats.DATE_SHORT,
        DD: Formats.DATE_MED,
        DDD: Formats.DATE_FULL,
        DDDD: Formats.DATE_HUGE,
        t: Formats.TIME_SIMPLE,
        tt: Formats.TIME_WITH_SECONDS,
        ttt: Formats.TIME_WITH_SHORT_OFFSET,
        tttt: Formats.TIME_WITH_LONG_OFFSET,
        T: Formats.TIME_24_SIMPLE,
        TT: Formats.TIME_24_WITH_SECONDS,
        TTT: Formats.TIME_24_WITH_SHORT_OFFSET,
        TTTT: Formats.TIME_24_WITH_LONG_OFFSET,
        f: Formats.DATETIME_SHORT,
        ff: Formats.DATETIME_MED,
        fff: Formats.DATETIME_FULL,
        ffff: Formats.DATETIME_HUGE,
        F: Formats.DATETIME_SHORT_WITH_SECONDS,
        FF: Formats.DATETIME_MED_WITH_SECONDS,
        FFF: Formats.DATETIME_FULL_WITH_SECONDS,
        FFFF: Formats.DATETIME_HUGE_WITH_SECONDS
      };

      /**
       * @private
       */

      var Formatter = function () {
        createClass(Formatter, null, [{
          key: 'create',
          value: function create(locale) {
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            var formatOpts = Object.assign({}, { round: true }, opts);
            return new Formatter(locale, formatOpts);
          }
        }, {
          key: 'parseFormat',
          value: function parseFormat(fmt) {
            var current = null,
                currentFull = '',
                bracketed = false;
            var splits = [];
            for (var i = 0; i < fmt.length; i++) {
              var c = fmt.charAt(i);
              if (c === "'") {
                if (currentFull.length > 0) {
                  splits.push({ literal: bracketed, val: currentFull });
                }
                current = null;
                currentFull = '';
                bracketed = !bracketed;
              } else if (bracketed) {
                currentFull += c;
              } else if (c === current) {
                currentFull += c;
              } else {
                if (currentFull.length > 0) {
                  splits.push({ literal: false, val: currentFull });
                }
                currentFull = c;
                current = c;
              }
            }

            if (currentFull.length > 0) {
              splits.push({ literal: bracketed, val: currentFull });
            }

            return splits;
          }
        }]);

        function Formatter(locale, formatOpts) {
          classCallCheck(this, Formatter);

          this.opts = formatOpts;
          this.loc = locale;
          this.systemLoc = null;
        }

        createClass(Formatter, [{
          key: 'formatWithSystemDefault',
          value: function formatWithSystemDefault(dt, opts) {
            if (this.systemLoc === null) {
              this.systemLoc = this.loc.redefaultToSystem();
            }
            var df = this.systemLoc.dtFormatter(dt, Object.assign({}, this.opts, opts));
            return df.format();
          }
        }, {
          key: 'formatDateTime',
          value: function formatDateTime(dt) {
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            var df = this.loc.dtFormatter(dt, Object.assign({}, this.opts, opts));
            return df.format();
          }
        }, {
          key: 'formatDateTimeParts',
          value: function formatDateTimeParts(dt) {
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            var df = this.loc.dtFormatter(dt, Object.assign({}, this.opts, opts));
            return df.formatToParts();
          }
        }, {
          key: 'resolvedOptions',
          value: function resolvedOptions(dt) {
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            var df = this.loc.dtFormatter(dt, Object.assign({}, this.opts, opts));
            return df.resolvedOptions();
          }
        }, {
          key: 'num',
          value: function num(n) {
            var p = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 0;

            var opts = Object.assign({}, this.opts);

            if (p > 0) {
              opts.padTo = p;
            }

            return this.loc.numberFormatter(opts).format(n);
          }
        }, {
          key: 'formatDateTimeFromString',
          value: function formatDateTimeFromString(dt, fmt) {
            var _this = this;

            var knownEnglish = this.loc.listingMode() === 'en';
            var string = function string(opts, extract) {
              return _this.loc.extract(dt, opts, extract);
            },
                formatOffset = function formatOffset(opts) {
              if (dt.isOffsetFixed && dt.offset === 0 && opts.allowZ) {
                return 'Z';
              }

              var hours = Math.trunc(dt.offset / 60),
                  minutes = Math.abs(dt.offset % 60),
                  sign = hours >= 0 ? '+' : '-',
                  base = '' + sign + Math.abs(hours);

              switch (opts.format) {
                case 'short':
                  return '' + sign + _this.num(Math.abs(hours), 2) + ':' + _this.num(minutes, 2);
                case 'narrow':
                  return minutes > 0 ? base + ':' + minutes : base;
                case 'techie':
                  return '' + sign + _this.num(Math.abs(hours), 2) + _this.num(minutes, 2);
                default:
                  throw new RangeError('Value format ' + opts.format + ' is out of range for property format');
              }
            },
                meridiem = function meridiem() {
              return knownEnglish ? English.meridiemForDateTime(dt) : string({ hour: 'numeric', hour12: true }, 'dayperiod');
            },
                month = function month(length, standalone) {
              return knownEnglish ? English.monthForDateTime(dt, length) : string(standalone ? { month: length } : { month: length, day: 'numeric' }, 'month');
            },
                weekday = function weekday(length, standalone) {
              return knownEnglish ? English.weekdayForDateTime(dt, length) : string(standalone ? { weekday: length } : { weekday: length, month: 'long', day: 'numeric' }, 'weekday');
            },
                maybeMacro = function maybeMacro(token) {
              var macro = tokenToObject[token];
              if (macro) {
                return _this.formatWithSystemDefault(dt, macro);
              } else {
                return token;
              }
            },
                era = function era(length) {
              return knownEnglish ? English.eraForDateTime(dt, length) : string({ era: length }, 'era');
            },
                tokenToString = function tokenToString(token) {
              var outputCal = _this.loc.outputCalendar;

              // Where possible: http://cldr.unicode.org/translation/date-time#TOC-Stand-Alone-vs.-Format-Styles
              switch (token) {
                // ms
                case 'S':
                  return _this.num(dt.millisecond);
                case 'u':
                // falls through
                case 'SSS':
                  return _this.num(dt.millisecond, 3);
                // seconds
                case 's':
                  return _this.num(dt.second);
                case 'ss':
                  return _this.num(dt.second, 2);
                // minutes
                case 'm':
                  return _this.num(dt.minute);
                case 'mm':
                  return _this.num(dt.minute, 2);
                // hours
                case 'h':
                  return _this.num(dt.hour % 12 === 0 ? 12 : dt.hour % 12);
                case 'hh':
                  return _this.num(dt.hour % 12 === 0 ? 12 : dt.hour % 12, 2);
                case 'H':
                  return _this.num(dt.hour);
                case 'HH':
                  return _this.num(dt.hour, 2);
                // offset
                case 'Z':
                  // like +6
                  return formatOffset({ format: 'narrow', allowZ: true });
                case 'ZZ':
                  // like +06:00
                  return formatOffset({ format: 'short', allowZ: true });
                case 'ZZZ':
                  // like +0600
                  return formatOffset({ format: 'techie', allowZ: false });
                case 'ZZZZ':
                  // like EST
                  return dt.offsetNameShort;
                case 'ZZZZZ':
                  // like Eastern Standard Time
                  return dt.offsetNameLong;
                // zone
                case 'z':
                  // like America/New_York
                  return dt.zoneName;
                // meridiems
                case 'a':
                  return meridiem();
                // dates
                case 'd':
                  return outputCal ? string({ day: 'numeric' }, 'day') : _this.num(dt.day);
                case 'dd':
                  return outputCal ? string({ day: '2-digit' }, 'day') : _this.num(dt.day, 2);
                // weekdays - standalone
                case 'c':
                  // like 1
                  return _this.num(dt.weekday);
                case 'ccc':
                  // like 'Tues'
                  return weekday('short', true);
                case 'cccc':
                  // like 'Tuesday'
                  return weekday('long', true);
                case 'ccccc':
                  // like 'T'
                  return weekday('narrow', true);
                // weekdays - format
                case 'E':
                  // like 1
                  return _this.num(dt.weekday);
                case 'EEE':
                  // like 'Tues'
                  return weekday('short', false);
                case 'EEEE':
                  // like 'Tuesday'
                  return weekday('long', false);
                case 'EEEEE':
                  // like 'T'
                  return weekday('narrow', false);
                // months - standalone
                case 'L':
                  // like 1
                  return outputCal ? string({ month: 'numeric', day: 'numeric' }, 'month') : _this.num(dt.month);
                case 'LL':
                  // like 01, doesn't seem to work
                  return outputCal ? string({ month: '2-digit', day: 'numeric' }, 'month') : _this.num(dt.month, 2);
                case 'LLL':
                  // like Jan
                  return month('short', true);
                case 'LLLL':
                  // like January
                  return month('long', true);
                case 'LLLLL':
                  // like J
                  return month('narrow', true);
                // months - format
                case 'M':
                  // like 1
                  return outputCal ? string({ month: 'numeric' }, 'month') : _this.num(dt.month);
                case 'MM':
                  // like 01
                  return outputCal ? string({ month: '2-digit' }, 'month') : _this.num(dt.month, 2);
                case 'MMM':
                  // like Jan
                  return month('short', false);
                case 'MMMM':
                  // like January
                  return month('long', false);
                case 'MMMMM':
                  // like J
                  return month('narrow', false);
                // years
                case 'y':
                  // like 2014
                  return outputCal ? string({ year: 'numeric' }, 'year') : _this.num(dt.year);
                case 'yy':
                  // like 14
                  return outputCal ? string({ year: '2-digit' }, 'year') : _this.num(dt.year.toString().slice(-2), 2);
                case 'yyyy':
                  // like 0012
                  return outputCal ? string({ year: 'numeric' }, 'year') : _this.num(dt.year, 4);
                case 'yyyyyy':
                  // like 000012
                  return outputCal ? string({ year: 'numeric' }, 'year') : _this.num(dt.year, 6);
                // eras
                case 'G':
                  // like AD
                  return era('short');
                case 'GG':
                  // like Anno Domini
                  return era('long');
                case 'GGGGG':
                  return era('narrow');
                case 'kk':
                  return _this.num(dt.weekYear.toString().slice(-2), 2);
                case 'kkkk':
                  return _this.num(dt.weekYear, 4);
                case 'W':
                  return _this.num(dt.weekNumber);
                case 'WW':
                  return _this.num(dt.weekNumber, 2);
                case 'o':
                  return _this.num(dt.ordinal);
                case 'ooo':
                  return _this.num(dt.ordinal, 3);
                default:
                  return maybeMacro(token);
              }
            };

            return stringifyTokens(Formatter.parseFormat(fmt), tokenToString);
          }
        }, {
          key: 'formatDurationFromString',
          value: function formatDurationFromString(dur, fmt) {
            var _this2 = this;

            var tokenToField = function tokenToField(token) {
              switch (token[0]) {
                case 'S':
                  return 'millisecond';
                case 's':
                  return 'second';
                case 'm':
                  return 'minute';
                case 'h':
                  return 'hour';
                case 'd':
                  return 'day';
                case 'M':
                  return 'month';
                case 'y':
                  return 'year';
                default:
                  return null;
              }
            },
                tokenToString = function tokenToString(lildur) {
              return function (token) {
                var mapped = tokenToField(token);
                if (mapped) {
                  return _this2.num(lildur.get(mapped), token.length);
                } else {
                  return token;
                }
              };
            },
                tokens = Formatter.parseFormat(fmt),
                realTokens = tokens.reduce(function (found, _ref) {
              var literal = _ref.literal,
                  val = _ref.val;
              return literal ? found : found.concat(val);
            }, []),
                collapsed = dur.shiftTo.apply(dur, toConsumableArray(realTokens.map(tokenToField).filter(function (t) {
              return t;
            })));
            return stringifyTokens(tokens, tokenToString(collapsed));
          }
        }]);
        return Formatter;
      }();

      var sysLocaleCache = null;
      function systemLocale() {
        if (sysLocaleCache) {
          return sysLocaleCache;
        } else if (Util.hasIntl()) {
          sysLocaleCache = new Intl.DateTimeFormat().resolvedOptions().locale;
          return sysLocaleCache;
        } else {
          sysLocaleCache = 'en-US';
          return sysLocaleCache;
        }
      }

      function intlConfigString(locale, numberingSystem, outputCalendar) {
        if (Util.hasIntl()) {
          locale = Array.isArray(locale) ? locale : [locale];

          if (outputCalendar || numberingSystem) {
            locale = locale.map(function (l) {
              l += '-u';

              if (outputCalendar) {
                l += '-ca-' + outputCalendar;
              }

              if (numberingSystem) {
                l += '-nu-' + numberingSystem;
              }
              return l;
            });
          }
          return locale;
        } else {
          return [];
        }
      }

      function mapMonths(f) {
        var ms = [];
        for (var i = 1; i <= 12; i++) {
          var dt = DateTime.utc(2016, i, 1);
          ms.push(f(dt));
        }
        return ms;
      }

      function mapWeekdays(f) {
        var ms = [];
        for (var i = 1; i <= 7; i++) {
          var dt = DateTime.utc(2016, 11, 13 + i);
          ms.push(f(dt));
        }
        return ms;
      }

      function listStuff(loc, length, defaultOK, englishFn, intlFn) {
        var mode = loc.listingMode(defaultOK);

        if (mode === 'error') {
          return null;
        } else if (mode === 'en') {
          return englishFn(length);
        } else {
          return intlFn(length);
        }
      }

      /**
       * @private
       */

      var PolyNumberFormatter = function () {
        function PolyNumberFormatter(opts) {
          classCallCheck(this, PolyNumberFormatter);

          this.padTo = opts.padTo || 0;
          this.round = opts.round || false;
        }

        createClass(PolyNumberFormatter, [{
          key: 'format',
          value: function format(i) {
            var maybeRounded = this.round ? Math.round(i) : i;
            return Util.padStart(maybeRounded.toString(), this.padTo);
          }
        }]);
        return PolyNumberFormatter;
      }();

      var PolyDateFormatter = function () {
        function PolyDateFormatter(dt, intl, opts) {
          classCallCheck(this, PolyDateFormatter);

          this.opts = opts;
          this.hasIntl = Util.hasIntl();

          var z = void 0;
          if (dt.zone.universal) {
            // if we have a fixed-offset zone that isn't actually UTC,
            // (like UTC+8), we need to make do with just displaying
            // the time in UTC; the formatter doesn't know how to handle UTC+8
            this.dt = dt.offset === 0 ? dt : DateTime.fromMillis(dt.ts + dt.offset * 60 * 1000);
            z = 'UTC';
          } else if (dt.zone.type === 'local') {
            this.dt = dt;
          } else {
            this.dt = dt;
            z = dt.zone.name;
          }

          if (this.hasIntl) {
            var realIntlOpts = Object.assign({}, this.opts);
            if (z) {
              realIntlOpts.timeZone = z;
            }
            this.dtf = new Intl.DateTimeFormat(intl, realIntlOpts);
          }
        }

        createClass(PolyDateFormatter, [{
          key: 'format',
          value: function format() {
            if (this.hasIntl) {
              return this.dtf.format(this.dt.toJSDate());
            } else {
              var tokenFormat = English.formatString(this.opts),
                  loc = Locale.create('en-US');
              return Formatter.create(loc).formatDateTimeFromString(this.dt, tokenFormat);
            }
          }
        }, {
          key: 'formatToParts',
          value: function formatToParts() {
            if (this.hasIntl && Util.hasFormatToParts()) {
              return this.dtf.formatToParts(this.dt.toJSDate());
            } else {
              // This is kind of a cop out. We actually could do this for English. However, we couldn't do it for intl strings
              // and IMO it's too weird to have an uncanny valley like that
              return [];
            }
          }
        }, {
          key: 'resolvedOptions',
          value: function resolvedOptions() {
            if (this.hasIntl) {
              return this.dtf.resolvedOptions();
            } else {
              return {
                locale: 'en-US',
                numberingSystem: 'latn',
                outputCalendar: 'gregory'
              };
            }
          }
        }]);
        return PolyDateFormatter;
      }();

      /**
       * @private
       */

      var Locale = function () {
        createClass(Locale, null, [{
          key: 'fromOpts',
          value: function fromOpts(opts) {
            return Locale.create(opts.locale, opts.numberingSystem, opts.outputCalendar, opts.defaultToEN);
          }
        }, {
          key: 'create',
          value: function create(locale, numberingSystem, outputCalendar) {
            var defaultToEN = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : false;

            var specifiedLocale = locale || Settings.defaultLocale,


            // the system locale is useful for human readable strings but annoying for parsing/formatting known formats
            localeR = specifiedLocale || (defaultToEN ? 'en-US' : systemLocale()),
                numberingSystemR = numberingSystem || Settings.defaultNumberingSystem,
                outputCalendarR = outputCalendar || Settings.defaultOutputCalendar;
            return new Locale(localeR, numberingSystemR, outputCalendarR, specifiedLocale);
          }
        }, {
          key: 'resetCache',
          value: function resetCache() {
            sysLocaleCache = null;
          }
        }, {
          key: 'fromObject',
          value: function fromObject() {
            var _ref = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {},
                locale = _ref.locale,
                numberingSystem = _ref.numberingSystem,
                outputCalendar = _ref.outputCalendar;

            return Locale.create(locale, numberingSystem, outputCalendar);
          }
        }]);

        function Locale(locale, numbering, outputCalendar, specifiedLocale) {
          classCallCheck(this, Locale);

          this.locale = locale;
          this.numberingSystem = numbering;
          this.outputCalendar = outputCalendar;
          this.intl = intlConfigString(this.locale, this.numberingSystem, this.outputCalendar);

          this.weekdaysCache = { format: {}, standalone: {} };
          this.monthsCache = { format: {}, standalone: {} };
          this.meridiemCache = null;
          this.eraCache = {};

          this.specifiedLocale = specifiedLocale;
        }

        // todo: cache me


        createClass(Locale, [{
          key: 'listingMode',
          value: function listingMode() {
            var defaultOk = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : true;

            var hasIntl = Util.hasIntl(),
                hasFTP = hasIntl && Util.hasFormatToParts(),
                isActuallyEn = this.locale === 'en' || this.locale.toLowerCase() === 'en-us' || hasIntl && Intl.DateTimeFormat(this.intl).resolvedOptions().locale.startsWith('en-us'),
                hasNoWeirdness = (this.numberingSystem === null || this.numberingSystem === 'latn') && (this.outputCalendar === null || this.outputCalendar === 'gregory');

            if (!hasFTP && !(isActuallyEn && hasNoWeirdness) && !defaultOk) {
              return 'error';
            } else if (!hasFTP || isActuallyEn && hasNoWeirdness) {
              return 'en';
            } else {
              return 'intl';
            }
          }
        }, {
          key: 'clone',
          value: function clone(alts) {
            if (!alts || Object.getOwnPropertyNames(alts).length === 0) {
              return this;
            } else {
              return Locale.create(alts.locale || this.specifiedLocale, alts.numberingSystem || this.numberingSystem, alts.outputCalendar || this.outputCalendar, alts.defaultToEN || false);
            }
          }
        }, {
          key: 'redefaultToEN',
          value: function redefaultToEN() {
            var alts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {};

            return this.clone(Object.assign({}, alts, { defaultToEN: true }));
          }
        }, {
          key: 'redefaultToSystem',
          value: function redefaultToSystem() {
            var alts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {};

            return this.clone(Object.assign({}, alts, { defaultToEN: false }));
          }
        }, {
          key: 'months',
          value: function months(length) {
            var _this = this;

            var format = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : false;
            var defaultOK = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : true;

            return listStuff(this, length, defaultOK, English.months, function () {
              var intl = format ? { month: length, day: 'numeric' } : { month: length },
                  formatStr = format ? 'format' : 'standalone';
              if (!_this.monthsCache[formatStr][length]) {
                _this.monthsCache[formatStr][length] = mapMonths(function (dt) {
                  return _this.extract(dt, intl, 'month');
                });
              }
              return _this.monthsCache[formatStr][length];
            });
          }
        }, {
          key: 'weekdays',
          value: function weekdays(length) {
            var _this2 = this;

            var format = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : false;
            var defaultOK = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : true;

            return listStuff(this, length, defaultOK, English.weekdays, function () {
              var intl = format ? { weekday: length, year: 'numeric', month: 'long', day: 'numeric' } : { weekday: length },
                  formatStr = format ? 'format' : 'standalone';
              if (!_this2.weekdaysCache[formatStr][length]) {
                _this2.weekdaysCache[formatStr][length] = mapWeekdays(function (dt) {
                  return _this2.extract(dt, intl, 'weekday');
                });
              }
              return _this2.weekdaysCache[formatStr][length];
            });
          }
        }, {
          key: 'meridiems',
          value: function meridiems() {
            var _this3 = this;

            var defaultOK = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : true;

            return listStuff(this, undefined, defaultOK, function () {
              return English.meridiems;
            }, function () {
              // In theory there could be aribitrary day periods. We're gonna assume there are exactly two
              // for AM and PM. This is probably wrong, but it's makes parsing way easier.
              if (!_this3.meridiemCache) {
                var intl = { hour: 'numeric', hour12: true };
                _this3.meridiemCache = [DateTime.utc(2016, 11, 13, 9), DateTime.utc(2016, 11, 13, 19)].map(function (dt) {
                  return _this3.extract(dt, intl, 'dayperiod');
                });
              }

              return _this3.meridiemCache;
            });
          }
        }, {
          key: 'eras',
          value: function eras(length) {
            var _this4 = this;

            var defaultOK = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : true;

            return listStuff(this, length, defaultOK, English.eras, function () {
              var intl = { era: length };

              // This is utter bullshit. Different calendars are going to define eras totally differently. What I need is the minimum set of dates
              // to definitely enumerate them.
              if (!_this4.eraCache[length]) {
                _this4.eraCache[length] = [DateTime.utc(-40, 1, 1), DateTime.utc(2017, 1, 1)].map(function (dt) {
                  return _this4.extract(dt, intl, 'era');
                });
              }

              return _this4.eraCache[length];
            });
          }
        }, {
          key: 'extract',
          value: function extract(dt, intlOpts, field) {
            var df = this.dtFormatter(dt, intlOpts),
                results = df.formatToParts(),
                matching = results.find(function (m) {
              return m.type.toLowerCase() === field;
            });

            return matching ? matching.value : null;
          }
        }, {
          key: 'numberFormatter',
          value: function numberFormatter() {
            var opts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {};
            var intlOpts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            if (Util.hasIntl()) {
              var realIntlOpts = Object.assign({ useGrouping: false }, intlOpts);

              if (opts.padTo > 0) {
                realIntlOpts.minimumIntegerDigits = opts.padTo;
              }

              if (opts.round) {
                realIntlOpts.maximumFractionDigits = 0;
              }

              return new Intl.NumberFormat(this.intl, realIntlOpts);
            } else {
              return new PolyNumberFormatter(opts);
            }
          }
        }, {
          key: 'dtFormatter',
          value: function dtFormatter(dt) {
            var intlOpts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            return new PolyDateFormatter(dt, this.intl, intlOpts);
          }
        }, {
          key: 'equals',
          value: function equals(other) {
            return this.locale === other.locale && this.numberingSystem === other.numberingSystem && this.outputCalendar === other.outputCalendar;
          }
        }]);
        return Locale;
      }();

      var now = function now() {
        return new Date().valueOf();
      };
      var defaultZone = null;
      var defaultLocale = null;
      var defaultNumberingSystem = null;
      var defaultOutputCalendar = null;
      var throwOnInvalid = false;

      /**
       * Settings contains static getters and setters that control Luxon's overall behavior. Luxon is a simple library with few options, but the ones it does have live here.
       */
      var Settings = function () {
        function Settings() {
          classCallCheck(this, Settings);
        }

        createClass(Settings, null, [{
          key: 'resetCaches',

          /**
           * Reset Luxon's global caches. Should only be necessary in testing scenarios.
           * @return {void}
           */
          value: function resetCaches() {
            Locale.resetCache();
          }
        }, {
          key: 'now',

          /**
           * Get the callback for returning the current timestamp.
           * @type {function}
           */
          get: function get$$1() {
            return now;
          }

          /**
           * Set the callback for returning the current timestamp.
           * @type {function}
           */

          , set: function set$$1(n) {
            now = n;
          }

          /**
           * Get the default time zone to create DateTimes in.
           * @type {string}
           */

        }, {
          key: 'defaultZoneName',
          get: function get$$1() {
            return (defaultZone || LocalZone.instance).name;
          }

          /**
           * Set the default time zone to create DateTimes in. Does not affect existing instances.
           * @type {string}
           */

          , set: function set$$1(z) {
            defaultZone = Util.normalizeZone(z);
          }

          /**
           * Get the default time zone object to create DateTimes in. Does not affect existing instances.
           * @type {Zone}
           */

        }, {
          key: 'defaultZone',
          get: function get$$1() {
            return defaultZone || LocalZone.instance;
          }

          /**
           * Get the default locale to create DateTimes with. Does not affect existing instances.
           * @type {string}
           */

        }, {
          key: 'defaultLocale',
          get: function get$$1() {
            return defaultLocale;
          }

          /**
           * Set the default locale to create DateTimes with. Does not affect existing instances.
           * @type {string}
           */

          , set: function set$$1(locale) {
            defaultLocale = locale;
          }

          /**
           * Get the default numbering system to create DateTimes with. Does not affect existing instances.
           * @type {string}
           */

        }, {
          key: 'defaultNumberingSystem',
          get: function get$$1() {
            return defaultNumberingSystem;
          }

          /**
           * Set the default numbering system to create DateTimes with. Does not affect existing instances.
           * @type {string}
           */

          , set: function set$$1(numberingSystem) {
            defaultNumberingSystem = numberingSystem;
          }

          /**
           * Get the default output calendar to create DateTimes with. Does not affect existing instances.
           * @type {string}
           */

        }, {
          key: 'defaultOutputCalendar',
          get: function get$$1() {
            return defaultOutputCalendar;
          }

          /**
           * Set the default output calendar to create DateTimes with. Does not affect existing instances.
           * @type {string}
           */

          , set: function set$$1(outputCalendar) {
            defaultOutputCalendar = outputCalendar;
          }

          /**
           * Get whether Luxon will throw when it encounters invalid DateTimes, Durations, or Intervals
           * @type {Zone}
           */

        }, {
          key: 'throwOnInvalid',
          get: function get$$1() {
            return throwOnInvalid;
          }

          /**
           * Set whether Luxon will throw when it encounters invalid DateTimes, Durations, or Intervals
           * @type {Zone}
           */

          , set: function set$$1(t) {
            throwOnInvalid = t;
          }
        }]);
        return Settings;
      }();

      /*
        This is just a junk drawer, containing anything used across multiple classes.
        Because Luxon is small(ish), this should stay small and we won't worry about splitting
        it up into, say, parsingUtil.js and basicUtil.js and so on. But they are divided up by feature area.
      */

      /**
       * @private
       */

      var Util = function () {
        function Util() {
          classCallCheck(this, Util);
        }

        createClass(Util, null, [{
          key: 'isUndefined',

          // TYPES

          value: function isUndefined(o) {
            return typeof o === 'undefined';
          }
        }, {
          key: 'isNumber',
          value: function isNumber(o) {
            return typeof o === 'number';
          }
        }, {
          key: 'isString',
          value: function isString(o) {
            return typeof o === 'string';
          }
        }, {
          key: 'isDate',
          value: function isDate(o) {
            return Object.prototype.toString.call(o) === '[object Date]';
          }

          // OBJECTS AND ARRAYS

        }, {
          key: 'maybeArray',
          value: function maybeArray(thing) {
            return Array.isArray(thing) ? thing : [thing];
          }
        }, {
          key: 'bestBy',
          value: function bestBy(arr, by, compare) {
            return arr.reduce(function (best, next) {
              var pair = [by(next), next];
              if (!best) {
                return pair;
              } else if (compare.apply(null, [best[0], pair[0]]) === best[0]) {
                return best;
              } else {
                return pair;
              }
            }, null)[1];
          }
        }, {
          key: 'pick',
          value: function pick(obj, keys) {
            return keys.reduce(function (a, k) {
              a[k] = obj[k];
              return a;
            }, {});
          }

          // NUMBERS AND STRINGS

        }, {
          key: 'numberBetween',
          value: function numberBetween(thing, bottom, top) {
            return Util.isNumber(thing) && thing >= bottom && thing <= top;
          }
        }, {
          key: 'padStart',
          value: function padStart(input) {
            var n = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 2;

            return ('0'.repeat(n) + input).slice(-n);
          }
        }, {
          key: 'parseMillis',
          value: function parseMillis(fraction) {
            if (fraction) {
              var f = parseFloat('0.' + fraction) * 1000;
              return Math.round(f);
            } else {
              return 0;
            }
          }

          // DATE BASICS

        }, {
          key: 'isLeapYear',
          value: function isLeapYear(year) {
            return year % 4 === 0 && (year % 100 !== 0 || year % 400 === 0);
          }
        }, {
          key: 'daysInYear',
          value: function daysInYear(year) {
            return Util.isLeapYear(year) ? 366 : 365;
          }
        }, {
          key: 'daysInMonth',
          value: function daysInMonth(year, month) {
            if (month === 2) {
              return Util.isLeapYear(year) ? 29 : 28;
            } else {
              return [31, null, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][month - 1];
            }
          }
        }, {
          key: 'untruncateYear',
          value: function untruncateYear(year) {
            if (year > 99) {
              return year;
            } else return year > 60 ? 1900 + year : 2000 + year;
          }

          // PARSING

        }, {
          key: 'parseZoneInfo',
          value: function parseZoneInfo(ts, offsetFormat, locale) {
            var timeZone = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : null;

            var date = new Date(ts),
                intl = {
              hour12: false,
              year: 'numeric',
              month: '2-digit',
              day: '2-digit',
              hour: '2-digit',
              minute: '2-digit'
            };

            if (timeZone) {
              intl.timeZone = timeZone;
            }

            var modified = Object.assign({ timeZoneName: offsetFormat }, intl),
                hasIntl = Util.hasIntl();

            if (hasIntl && Util.hasFormatToParts()) {
              var parsed = new Intl.DateTimeFormat(locale, modified).formatToParts(date).find(function (m) {
                return m.type.toLowerCase() === 'timezonename';
              });
              return parsed ? parsed.value : null;
            } else if (hasIntl) {
              // this probably doesn't work for all locales
              var without = new Intl.DateTimeFormat(locale, intl).format(date),
                  included = new Intl.DateTimeFormat(locale, modified).format(date),
                  diffed = included.substring(without.length),
                  trimmed = diffed.replace(/^[, ]+/, '');
              return trimmed;
            } else {
              return null;
            }
          }

          // signedOffset('-5', '30') -> -330

        }, {
          key: 'signedOffset',
          value: function signedOffset(offHourStr, offMinuteStr) {
            var offHour = parseInt(offHourStr, 10) || 0,
                offMin = parseInt(offMinuteStr, 10) || 0,
                offMinSigned = offHour < 0 ? -offMin : offMin;
            return offHour * 60 + offMinSigned;
          }

          // COERCION

        }, {
          key: 'friendlyDuration',
          value: function friendlyDuration(duration) {
            if (Util.isNumber(duration)) {
              return Duration.fromMillis(duration);
            } else if (duration instanceof Duration) {
              return duration;
            } else if (duration instanceof Object) {
              return Duration.fromObject(duration);
            } else {
              throw new InvalidArgumentError('Unknown duration argument');
            }
          }
        }, {
          key: 'friendlyDateTime',
          value: function friendlyDateTime(dateTimeish) {
            if (dateTimeish instanceof DateTime) {
              return dateTimeish;
            } else if (dateTimeish.valueOf && Util.isNumber(dateTimeish.valueOf())) {
              return DateTime.fromJSDate(dateTimeish);
            } else if (dateTimeish instanceof Object) {
              return DateTime.fromObject(dateTimeish);
            } else {
              throw new InvalidArgumentError('Unknown datetime argument');
            }
          }
        }, {
          key: 'normalizeZone',
          value: function normalizeZone(input) {
            if (Util.isUndefined(input) || input === null) {
              return LocalZone.instance;
            } else if (input instanceof Zone) {
              return input;
            } else if (Util.isString(input)) {
              var lowered = input.toLowerCase();
              if (lowered === 'local') return LocalZone.instance;else if (lowered === 'utc') return FixedOffsetZone.utcInstance;else if (IANAZone.isValidSpecier(lowered)) return new IANAZone(input);else return FixedOffsetZone.parseSpecifier(lowered) || Settings.defaultZone;
            } else if (Util.isNumber(input)) {
              return FixedOffsetZone.instance(input);
            } else if ((typeof input === 'undefined' ? 'undefined' : _typeof(input)) === 'object' && input.offset) {
              // This is dumb, but the instanceof check above doesn't seem to really work
              // so we're duck checking it
              return input;
            } else {
              return Settings.defaultZone;
            }
          }
        }, {
          key: 'normalizeObject',
          value: function normalizeObject(obj, normalizer) {
            var ignoreUnknown = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : false;

            var normalized = {};
            for (var u in obj) {
              if (obj.hasOwnProperty(u)) {
                var v = obj[u];
                if (v !== null && !Util.isUndefined(v) && !Number.isNaN(v)) {
                  var mapped = normalizer(u, ignoreUnknown);
                  if (mapped) {
                    normalized[mapped] = v;
                  }
                }
              }
            }
            return normalized;
          }
        }, {
          key: 'timeObject',
          value: function timeObject(obj) {
            return Util.pick(obj, ['hour', 'minute', 'second', 'millisecond']);
          }

          // CAPABILITIES

        }, {
          key: 'hasIntl',
          value: function hasIntl() {
            return typeof Intl !== 'undefined' && Intl.DateTimeFormat;
          }
        }, {
          key: 'hasFormatToParts',
          value: function hasFormatToParts() {
            return !Util.isUndefined(Intl.DateTimeFormat.prototype.formatToParts);
          }
        }]);
        return Util;
      }();

      /*
      This file handles parsing for well-specified formats. Here's how it works:
       * Two things go into parsing: a regex to match with and an extractor to take apart the groups in the match.
       * An extractor is just a function that takes a regex match array and returns a { year: ..., month: ... } object
       * parse() does the work of executing the regex and applying the extractor. It takes multiple regex/extractor pairs to try in sequence.
       * Extractors can take a "cursor" representing the offset in the match to look at. This makes it easy to combine extractors.
       * combineExtractors() does the work of combining them, keeping track of the cursor through multiple extractions.
       * Some extractions are super dumb and simpleParse and fromStrings help DRY them.
      */

      function combineRegexes() {
        for (var _len = arguments.length, regexes = Array(_len), _key = 0; _key < _len; _key++) {
          regexes[_key] = arguments[_key];
        }

        var full = regexes.reduce(function (f, r) {
          return f + r.source;
        }, '');
        return RegExp('^' + full + '$');
      }

      function combineExtractors() {
        for (var _len2 = arguments.length, extractors = Array(_len2), _key2 = 0; _key2 < _len2; _key2++) {
          extractors[_key2] = arguments[_key2];
        }

        return function (m) {
          return extractors.reduce(function (_ref, ex) {
            var _ref2 = slicedToArray(_ref, 3),
                mergedVals = _ref2[0],
                mergedZone = _ref2[1],
                cursor = _ref2[2];

            var _ex = ex(m, cursor),
                _ex2 = slicedToArray(_ex, 3),
                val = _ex2[0],
                zone = _ex2[1],
                next = _ex2[2];

            return [Object.assign(mergedVals, val), mergedZone || zone, next];
          }, [{}, null, 1]).slice(0, 2);
        };
      }

      function parse(s) {
        if (s == null) {
          return [null, null];
        }

        for (var _len3 = arguments.length, patterns = Array(_len3 > 1 ? _len3 - 1 : 0), _key3 = 1; _key3 < _len3; _key3++) {
          patterns[_key3 - 1] = arguments[_key3];
        }

        var _iteratorNormalCompletion = true;
        var _didIteratorError = false;
        var _iteratorError = undefined;

        try {
          for (var _iterator = patterns[Symbol.iterator](), _step; !(_iteratorNormalCompletion = (_step = _iterator.next()).done); _iteratorNormalCompletion = true) {
            var _ref3 = _step.value;

            var _ref4 = slicedToArray(_ref3, 2);

            var regex = _ref4[0];
            var extractor = _ref4[1];

            var m = regex.exec(s);
            if (m) {
              return extractor(m);
            }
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

        return [null, null];
      }

      function simpleParse() {
        for (var _len4 = arguments.length, keys = Array(_len4), _key4 = 0; _key4 < _len4; _key4++) {
          keys[_key4] = arguments[_key4];
        }

        return function (match, cursor) {
          var ret = {};
          var i = void 0;

          for (i = 0; i < keys.length; i++) {
            ret[keys[i]] = parseInt(match[cursor + i]);
          }
          return [ret, null, cursor + i];
        };
      }

      // ISO and SQL parsing
      var offsetRegex = /(?:(Z)|([+-]\d\d)(?::?(\d\d))?)/;
      var isoTimeBaseRegex = /(\d\d)(?::?(\d\d)(?::?(\d\d)(?:[.,](\d{1,9}))?)?)?/;
      var isoTimeRegex = RegExp('' + isoTimeBaseRegex.source + offsetRegex.source + '?');
      var isoTimeExtensionRegex = RegExp('(?:T' + isoTimeRegex.source + ')?');
      var isoYmdRegex = /([+-]\d{6}|\d{4})(?:-?(\d\d)(?:-?(\d\d))?)?/;
      var isoWeekRegex = /(\d{4})-?W(\d\d)-?(\d)/;
      var isoOrdinalRegex = /(\d{4})-?(\d{3})/;
      var extractISOWeekData = simpleParse('weekYear', 'weekNumber', 'weekDay');
      var extractISOOrdinalData = simpleParse('year', 'ordinal');
      var sqlYmdRegex = /(\d{4})-(\d\d)-(\d\d)/;
      var sqlTimeRegex = RegExp(isoTimeBaseRegex.source + ' ?(?:' + offsetRegex.source + '|([a-zA-Z_]{1,256}/[a-zA-Z_]{1,256}))?');
      var sqlTimeExtensionRegex = RegExp('(?: ' + sqlTimeRegex.source + ')?');

      function extractISOYmd(match, cursor) {
        var item = {
          year: parseInt(match[cursor]),
          month: parseInt(match[cursor + 1]) || 1,
          day: parseInt(match[cursor + 2]) || 1
        };

        return [item, null, cursor + 3];
      }

      function extractISOTime(match, cursor) {
        var item = {
          hour: parseInt(match[cursor]) || 0,
          minute: parseInt(match[cursor + 1]) || 0,
          second: parseInt(match[cursor + 2]) || 0,
          millisecond: Util.parseMillis(match[cursor + 3])
        };

        return [item, null, cursor + 4];
      }

      function extractISOOffset(match, cursor) {
        var local = !match[cursor] && !match[cursor + 1],
            fullOffset = Util.signedOffset(match[cursor + 1], match[cursor + 2]),
            zone = local ? null : FixedOffsetZone.instance(fullOffset);
        return [{}, zone, cursor + 3];
      }

      function extractIANAZone(match, cursor) {
        var zone = match[cursor] ? new IANAZone(match[cursor]) : null;
        return [{}, zone, cursor + 1];
      }

      // ISO duration parsing

      var isoDuration = /^P(?:(?:(\d{1,9})Y)?(?:(\d{1,9})M)?(?:(\d{1,9})D)?(?:T(?:(\d{1,9})H)?(?:(\d{1,9})M)?(?:(\d{1,9})S)?)?|(\d{1,9})W)$/;

      function extractISODuration(match) {
        var _match = slicedToArray(match, 8),
            yearStr = _match[1],
            monthStr = _match[2],
            dayStr = _match[3],
            hourStr = _match[4],
            minuteStr = _match[5],
            secondStr = _match[6],
            weekStr = _match[7];

        return {
          years: parseInt(yearStr),
          months: parseInt(monthStr),
          weeks: parseInt(weekStr),
          days: parseInt(dayStr),
          hours: parseInt(hourStr),
          minutes: parseInt(minuteStr),
          seconds: parseInt(secondStr)
        };
      }

      // These are a little braindead. EDT *should* tell us that we're in, say, America/New_York
      // and not just that we're in -240 *right now*. But since I don't think these are used that often
      // I'm just going to ignore that
      var obsOffsets = {
        GMT: 0,
        EDT: -4 * 60,
        EST: -5 * 60,
        CDT: -5 * 60,
        CST: -6 * 60,
        MDT: -6 * 60,
        MST: -7 * 60,
        PDT: -7 * 60,
        PST: -8 * 60
      };

      function fromStrings(weekdayStr, yearStr, monthStr, dayStr, hourStr, minuteStr, secondStr) {
        var result = {
          year: yearStr.length === 2 ? Util.untruncateYear(parseInt(yearStr)) : parseInt(yearStr),
          month: monthStr.length === 2 ? parseInt(monthStr, 10) : English.monthsShort.indexOf(monthStr) + 1,
          day: parseInt(dayStr),
          hour: parseInt(hourStr),
          minute: parseInt(minuteStr)
        };

        if (secondStr) result.second = parseInt(secondStr);
        if (weekdayStr) {
          result.weekday = weekdayStr.length > 3 ? English.weekdaysLong.indexOf(weekdayStr) + 1 : English.weekdaysShort.indexOf(weekdayStr) + 1;
        }

        return result;
      }

      // RFC 2822/5322
      var rfc2822 = /^(?:(Mon|Tue|Wed|Thu|Fri|Sat|Sun),\s)?(\d{1,2})\s(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s(\d{2,4})\s(\d\d):(\d\d)(?::(\d\d))?\s(?:(UT|GMT|[ECMP][SD]T)|([Zz])|(?:([+-]\d\d)(\d\d)))$/;

      function extractRFC2822(match) {
        var _match2 = slicedToArray(match, 12),
            weekdayStr = _match2[1],
            dayStr = _match2[2],
            monthStr = _match2[3],
            yearStr = _match2[4],
            hourStr = _match2[5],
            minuteStr = _match2[6],
            secondStr = _match2[7],
            obsOffset = _match2[8],
            milOffset = _match2[9],
            offHourStr = _match2[10],
            offMinuteStr = _match2[11],
            result = fromStrings(weekdayStr, yearStr, monthStr, dayStr, hourStr, minuteStr, secondStr);

        var offset = void 0;
        if (obsOffset) {
          offset = obsOffsets[obsOffset];
        } else if (milOffset) {
          offset = 0;
        } else {
          offset = Util.signedOffset(offHourStr, offMinuteStr);
        }

        return [result, new FixedOffsetZone(offset)];
      }

      function preprocessRFC2822(s) {
        // Remove comments and folding whitespace and replace multiple-spaces with a single space
        return s.replace(/\([^)]*\)|[\n\t]/g, ' ').replace(/(\s\s+)/g, ' ').trim();
      }

      // http date

      var rfc1123 = /^(Mon|Tue|Wed|Thu|Fri|Sat|Sun), (\d\d) (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) (\d{4}) (\d\d):(\d\d):(\d\d) GMT$/;
      var rfc850 = /^(Monday|Tuesday|Wedsday|Thursday|Friday|Saturday|Sunday), (\d\d)-(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)-(\d\d) (\d\d):(\d\d):(\d\d) GMT$/;
      var ascii = /^(Mon|Tue|Wed|Thu|Fri|Sat|Sun) (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) ( \d|\d\d) (\d\d):(\d\d):(\d\d) (\d{4})$/;

      function extractRFC1123Or850(match) {
        var _match3 = slicedToArray(match, 8),
            weekdayStr = _match3[1],
            dayStr = _match3[2],
            monthStr = _match3[3],
            yearStr = _match3[4],
            hourStr = _match3[5],
            minuteStr = _match3[6],
            secondStr = _match3[7],
            result = fromStrings(weekdayStr, yearStr, monthStr, dayStr, hourStr, minuteStr, secondStr);

        return [result, FixedOffsetZone.utcInstance];
      }

      function extractASCII(match) {
        var _match4 = slicedToArray(match, 8),
            weekdayStr = _match4[1],
            monthStr = _match4[2],
            dayStr = _match4[3],
            hourStr = _match4[4],
            minuteStr = _match4[5],
            secondStr = _match4[6],
            yearStr = _match4[7],
            result = fromStrings(weekdayStr, yearStr, monthStr, dayStr, hourStr, minuteStr, secondStr);

        return [result, FixedOffsetZone.utcInstance];
      }

      /**
       * @private
       */

      var RegexParser = function () {
        function RegexParser() {
          classCallCheck(this, RegexParser);
        }

        createClass(RegexParser, null, [{
          key: 'parseISODate',
          value: function parseISODate(s) {
            return parse(s, [combineRegexes(isoYmdRegex, isoTimeExtensionRegex), combineExtractors(extractISOYmd, extractISOTime, extractISOOffset)], [combineRegexes(isoWeekRegex, isoTimeExtensionRegex), combineExtractors(extractISOWeekData, extractISOTime, extractISOOffset)], [combineRegexes(isoOrdinalRegex, isoTimeExtensionRegex), combineExtractors(extractISOOrdinalData, extractISOTime)], [combineRegexes(isoTimeRegex), combineExtractors(extractISOTime, extractISOOffset)]);
          }
        }, {
          key: 'parseRFC2822Date',
          value: function parseRFC2822Date(s) {
            return parse(preprocessRFC2822(s), [rfc2822, extractRFC2822]);
          }
        }, {
          key: 'parseHTTPDate',
          value: function parseHTTPDate(s) {
            return parse(s, [rfc1123, extractRFC1123Or850], [rfc850, extractRFC1123Or850], [ascii, extractASCII]);
          }
        }, {
          key: 'parseISODuration',
          value: function parseISODuration(s) {
            return parse(s, [isoDuration, extractISODuration]);
          }
        }, {
          key: 'parseSQL',
          value: function parseSQL(s) {
            return parse(s, [combineRegexes(sqlYmdRegex, sqlTimeExtensionRegex), combineExtractors(extractISOYmd, extractISOTime, extractISOOffset, extractIANAZone)], [combineRegexes(sqlTimeRegex), combineExtractors(extractISOTime, extractISOOffset, extractIANAZone)]);
          }
        }]);
        return RegexParser;
      }();

      var INVALID$1 = 'Invalid Duration';

      // unit conversion constants
      var lowOrderMatrix = {
        weeks: {
          days: 7,
          hours: 7 * 24,
          minutes: 7 * 24 * 60,
          seconds: 7 * 24 * 60 * 60,
          milliseconds: 7 * 24 * 60 * 60 * 1000
        },
        days: {
          hours: 24,
          minutes: 24 * 60,
          seconds: 24 * 60 * 60,
          milliseconds: 24 * 60 * 60 * 1000
        },
        hours: { minutes: 60, seconds: 60 * 60, milliseconds: 60 * 60 * 1000 },
        minutes: { seconds: 60, milliseconds: 60 * 1000 },
        seconds: { milliseconds: 1000 }
      };
      var casualMatrix = Object.assign({
        years: {
          months: 12,
          weeks: 52,
          days: 365,
          hours: 365 * 24,
          minutes: 365 * 24 * 60,
          seconds: 365 * 24 * 60 * 60,
          milliseconds: 365 * 24 * 60 * 60 * 1000
        },
        months: {
          weeks: 4,
          days: 30,
          hours: 30 * 24,
          minutes: 30 * 24 * 60,
          seconds: 30 * 24 * 60 * 60,
          milliseconds: 30 * 24 * 60 * 60 * 1000
        }
      }, lowOrderMatrix);
      var daysInYearAccurate = 146097.0 / 400;
      var daysInMonthAccurate = 146097.0 / 4800;
      var accurateMatrix = Object.assign({
        years: {
          months: 12,
          weeks: daysInYearAccurate / 7,
          days: daysInYearAccurate,
          hours: daysInYearAccurate * 24,
          minutes: daysInYearAccurate * 24 * 60,
          seconds: daysInYearAccurate * 24 * 60 * 60,
          milliseconds: daysInYearAccurate * 24 * 60 * 60 * 1000
        },
        months: {
          weeks: daysInMonthAccurate / 7,
          days: daysInMonthAccurate,
          hours: daysInYearAccurate * 24,
          minutes: daysInYearAccurate * 24 * 60,
          seconds: daysInYearAccurate * 24 * 60 * 60,
          milliseconds: daysInYearAccurate * 24 * 60 * 60 * 1000
        }
      }, lowOrderMatrix);

      // units ordered by size
      var orderedUnits$1 = ['years', 'months', 'weeks', 'days', 'hours', 'minutes', 'seconds', 'milliseconds'];

      // clone really means "create another instance just like this one, but with these changes"
      function clone$1(dur, alts) {
        var clear = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : false;

        // deep merge for vals
        var conf = {
          values: clear ? alts.values : Object.assign({}, dur.values, alts.values || {}),
          loc: dur.loc.clone(alts.loc),
          conversionAccuracy: alts.conversionAccuracy || dur.conversionAccuracy
        };
        return new Duration(conf);
      }

      // some functions really care about the absolute value of a duration, so combined with
      // normalize() this tells us whether this duration is positive or negative
      function isHighOrderNegative(obj) {
        // only rule is that the highest-order part must be non-negative
        var _iteratorNormalCompletion = true;
        var _didIteratorError = false;
        var _iteratorError = undefined;

        try {
          for (var _iterator = orderedUnits$1[Symbol.iterator](), _step; !(_iteratorNormalCompletion = (_step = _iterator.next()).done); _iteratorNormalCompletion = true) {
            var k = _step.value;

            if (obj[k]) return obj[k] < 0;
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

        return false;
      }

      /**
       * A Duration object represents a period of time, like "2 months" or "1 day, 1 hour". Conceptually, it's just a map of units to their quantities, accompanied by some additional configuration and methods for creating, parsing, interrogating, transforming, and formatting them. They can be used on their own or in conjunction with other Luxon types; for example, you can use {@link DateTime.plus} to add a Duration object to a DateTime, producing another DateTime.
       *
       * Here is a brief overview of commonly used methods and getters in Duration:
       *
       * * **Creation** To create a Duration, use {@link Duration.fromMillis}, {@link Duration.fromObject}, or {@link Duration.fromISO}.
       * * **Unit values** See the {@link years}, {@link months}, {@link weeks}, {@link days}, {@link hours}, {@link minutes}, {@link seconds}, {@link milliseconds} accessors.
       * * **Configuration** See  {@link locale} and {@link numberingSystem} accessors.
       * * **Transformation** To create new Durations out of old ones use {@link plus}, {@link minus}, {@link normalize}, {@link set}, {@link reconfigure}, {@link shiftTo}, and {@link negate}.
       * * **Output** To convert the Duration into other representations, see {@link as}, {@link toISO}, {@link toFormat}, and {@link toJSON}
       *
       * There's are more methods documented below. In addition, for more information on subtler topics like internationalization and validity, see the external documentation.
       */
      var Duration = function () {
        /**
         * @private
         */
        function Duration(config) {
          classCallCheck(this, Duration);

          var accurate = config.conversionAccuracy === 'longterm' || false;
          /**
           * @access private
           */
          this.values = config.values;
          /**
           * @access private
           */
          this.loc = config.loc || Locale.create();
          /**
           * @access private
           */
          this.conversionAccuracy = accurate ? 'longterm' : 'casual';
          /**
           * @access private
           */
          this.invalid = config.invalidReason || null;
          /**
           * @access private
           */
          this.matrix = accurate ? accurateMatrix : casualMatrix;
        }

        /**
         * Create Duration from a number of milliseconds.
         * @param {number} count of milliseconds
         * @param {Object} opts - options for parsing
         * @param {string} [obj.locale='en-US'] - the locale to use
         * @param {string} obj.numberingSystem - the numbering system to use
         * @param {string} [obj.conversionAccuracy='casual'] - the conversion system to use
         * @return {Duration}
         */

        createClass(Duration, [{
          key: 'toFormat',

          /**
           * Returns a string representation of this Duration formatted according to the specified format string.
           * @param {string} fmt - the format string
           * @param {object} opts - options
           * @param {boolean} opts.round - round numerical values
           * @return {string}
           */
          value: function toFormat(fmt) {
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            return this.isValid ? Formatter.create(this.loc, opts).formatDurationFromString(this, fmt) : INVALID$1;
          }

          /**
           * Returns a Javascript object with this Duration's values.
           * @param opts - options for generating the object
           * @param {boolean} [opts.includeConfig=false] - include configuration attributes in the output
           * @example Duration.fromObject({ years: 1, days: 6, seconds: 2 }).toObject() //=> { years: 1, days: 6, seconds: 2 }
           * @return {object}
           */

        }, {
          key: 'toObject',
          value: function toObject() {
            var opts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {};

            if (!this.isValid) return {};

            var base = Object.assign({}, this.values);

            if (opts.includeConfig) {
              base.conversionAccuracy = this.conversionAccuracy;
              base.numberingSystem = this.loc.numberingSystem;
              base.locale = this.loc.locale;
            }
            return base;
          }

          /**
           * Returns an ISO 8601-compliant string representation of this Duration.
           * @see https://en.wikipedia.org/wiki/ISO_8601#Durations
           * @example Duration.fromObject({ years: 3, seconds: 45 }).toISO() //=> 'P3YT45S'
           * @example Duration.fromObject({ months: 4, seconds: 45 }).toISO() //=> 'P4MT45S'
           * @example Duration.fromObject({ months: 5 }).toISO() //=> 'P5M'
           * @example Duration.fromObject({ minutes: 5 }).toISO() //=> 'PT5M'
           * @return {string}
           */

        }, {
          key: 'toISO',
          value: function toISO() {
            // we could use the formatter, but this is an easier way to get the minimum string
            if (!this.isValid) return null;

            var s = 'P',
                norm = this.normalize();

            // ISO durations are always positive, so take the absolute value
            norm = isHighOrderNegative(norm.values) ? norm.negate() : norm;

            if (norm.years > 0) s += norm.years + 'Y';
            if (norm.months > 0) s += norm.months + 'M';
            if (norm.days > 0 || norm.weeks > 0) s += norm.days + norm.weeks * 7 + 'D';
            if (norm.hours > 0 || norm.minutes > 0 || norm.seconds > 0 || norm.milliseconds > 0) s += 'T';
            if (norm.hours > 0) s += norm.hours + 'H';
            if (norm.minutes > 0) s += norm.minutes + 'M';
            if (norm.seconds > 0) s += norm.seconds + 'S';
            return s;
          }

          /**
           * Returns an ISO 8601 representation of this Duration appropriate for use in JSON.
           * @return {string}
           */

        }, {
          key: 'toJSON',
          value: function toJSON() {
            return this.toISO();
          }

          /**
           * Returns an ISO 8601 representation of this Duration appropriate for use in debugging.
           * @return {string}
           */

        }, {
          key: 'toString',
          value: function toString() {
            return this.toISO();
          }

          /**
           * Returns a string representation of this Duration appropriate for the REPL.
           * @return {string}
           */

        }, {
          key: 'inspect',
          value: function inspect() {
            if (this.isValid) {
              return 'Duration {\n  values: ' + this.toISO() + ',\n  locale: ' + this.locale + ',\n  conversionAccuracy: ' + this.conversionAccuracy + ' }';
            } else {
              return 'Duration { Invalid, reason: ' + this.invalidReason + ' }';
            }
          }

          /**
           * Make this Duration longer by the specified amount. Return a newly-constructed Duration.
           * @param {Duration|number|object} duration - The amount to add. Either a Luxon Duration, a number of milliseconds, the object argument to Duration.fromObject()
           * @return {Duration}
           */

        }, {
          key: 'plus',
          value: function plus(duration) {
            if (!this.isValid) return this;

            var dur = Util.friendlyDuration(duration),
                result = {};

            var _iteratorNormalCompletion2 = true;
            var _didIteratorError2 = false;
            var _iteratorError2 = undefined;

            try {
              for (var _iterator2 = orderedUnits$1[Symbol.iterator](), _step2; !(_iteratorNormalCompletion2 = (_step2 = _iterator2.next()).done); _iteratorNormalCompletion2 = true) {
                var k = _step2.value;

                var val = dur.get(k) + this.get(k);
                if (val !== 0) {
                  result[k] = val;
                }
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

            return clone$1(this, { values: result }, true);
          }

          /**
           * Make this Duration shorter by the specified amount. Return a newly-constructed Duration.
           * @param {Duration|number|object} duration - The amount to subtract. Either a Luxon Duration, a number of milliseconds, the object argument to Duration.fromObject()
           * @return {Duration}
           */

        }, {
          key: 'minus',
          value: function minus(duration) {
            if (!this.isValid) return this;

            var dur = Util.friendlyDuration(duration);
            return this.plus(dur.negate());
          }

          /**
           * Get the value of unit.
           * @param {string} unit - a unit such as 'minute' or 'day'
           * @example Duration.fromObject({years: 2, days: 3}).years //=> 2
           * @example Duration.fromObject({years: 2, days: 3}).months //=> 0
           * @example Duration.fromObject({years: 2, days: 3}).days //=> 3
           * @return {number}
           */

        }, {
          key: 'get',
          value: function get$$1(unit) {
            return this[Duration.normalizeUnit(unit)];
          }

          /**
           * "Set" the values of specified units. Return a newly-constructed Duration.
           * @param {object} values - a mapping of units to numbers
           * @example dur.set({ years: 2017 })
           * @example dur.set({ hours: 8, minutes: 30 })
           * @return {Duration}
           */

        }, {
          key: 'set',
          value: function set$$1(values) {
            var mixed = Object.assign(this.values, Util.normalizeObject(values, Duration.normalizeUnit));
            return clone$1(this, { values: mixed });
          }

          /**
           * "Set" the locale and/or numberingSystem.  Returns a newly-constructed Duration.
           * @example dur.reconfigure({ locale: 'en-GB' })
           * @return {Duration}
           */

        }, {
          key: 'reconfigure',
          value: function reconfigure() {
            var _ref = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {},
                locale = _ref.locale,
                numberingSystem = _ref.numberingSystem,
                conversionAccuracy = _ref.conversionAccuracy;

            var loc = this.loc.clone({ locale: locale, numberingSystem: numberingSystem }),
                opts = { loc: loc };

            if (conversionAccuracy) {
              opts.conversionAccuracy = conversionAccuracy;
            }

            return clone$1(this, opts);
          }

          /**
           * Return the length of the duration in the specified unit.
           * @param {string} unit - a unit such as 'minutes' or 'days'
           * @example Duration.fromObject({years: 1}).as('days') //=> 365
           * @example Duration.fromObject({years: 1}).as('months') //=> 12
           * @example Duration.fromObject({hours: 60}).as('days') //=> 2.5
           * @return {number}
           */

        }, {
          key: 'as',
          value: function as(unit) {
            return this.isValid ? this.shiftTo(unit).get(unit) : NaN;
          }

          /**
           * Reduce this Duration to its canonical representation in its current units.
           * @example Duration.fromObject({ years: 2, days: 5000 }).normalize().toObject() //=> { years: 15, days: 255 }
           * @example Duration.fromObject({ hours: 12, minutes: -45 }).normalize().toObject() //=> { hours: 11, minutes: 15 }
           * @return {Duration}
           */

        }, {
          key: 'normalize',
          value: function normalize() {
            if (!this.isValid) return this;

            var neg = isHighOrderNegative(this.values),
                dur = neg ? this.negate() : this,
                shifted = dur.shiftTo.apply(dur, toConsumableArray(Object.keys(this.values)));
            return neg ? shifted.negate() : shifted;
          }

          /**
           * Convert this Duration into its representation in a different set of units.
           * @example Duration.fromObject({ hours: 1, seconds: 30 }).shiftTo('minutes', 'milliseconds').toObject() //=> { minutes: 60, milliseconds: 30000 }
           * @return {Duration}
           */

        }, {
          key: 'shiftTo',
          value: function shiftTo() {
            for (var _len = arguments.length, units = Array(_len), _key = 0; _key < _len; _key++) {
              units[_key] = arguments[_key];
            }

            if (!this.isValid) return this;

            if (units.length === 0) {
              return this;
            }

            units = units.map(function (u) {
              return Duration.normalizeUnit(u);
            });

            var built = {},
                accumulated = {},
                vals = this.toObject();
            var lastUnit = void 0;

            var _iteratorNormalCompletion3 = true;
            var _didIteratorError3 = false;
            var _iteratorError3 = undefined;

            try {
              for (var _iterator3 = orderedUnits$1[Symbol.iterator](), _step3; !(_iteratorNormalCompletion3 = (_step3 = _iterator3.next()).done); _iteratorNormalCompletion3 = true) {
                var k = _step3.value;

                if (units.indexOf(k) >= 0) {
                  lastUnit = k;

                  var own = 0;

                  // anything we haven't boiled down yet should get boiled to this unit
                  for (var ak in accumulated) {
                    if (accumulated.hasOwnProperty(ak)) {
                      own += this.matrix[ak][k] * accumulated[ak];
                      accumulated[ak] = 0;
                    }
                  }

                  // plus anything that's already in this unit
                  if (Util.isNumber(vals[k])) {
                    own += vals[k];
                  }

                  var i = Math.trunc(own);
                  built[k] = i;
                  accumulated[k] = own - i;

                  // plus anything further down the chain that should be rolled up in to this
                  for (var down in vals) {
                    if (orderedUnits$1.indexOf(down) > orderedUnits$1.indexOf(k)) {
                      var conv = this.matrix[k][down],
                          added = Math.floor(vals[down] / conv);
                      built[k] += added;
                      vals[down] -= added * conv;
                    }
                  }
                  // otherwise, keep it in the wings to boil it later
                } else if (Util.isNumber(vals[k])) {
                  accumulated[k] = vals[k];
                }
              }

              // anything leftover becomes the decimal for the last unit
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

            if (lastUnit) {
              for (var key in accumulated) {
                if (accumulated.hasOwnProperty(key)) {
                  if (accumulated[key] > 0) {
                    built[lastUnit] += key === lastUnit ? accumulated[key] : accumulated[key] / this.matrix[lastUnit][key];
                  }
                }
              }
            }
            return clone$1(this, { values: built }, true);
          }

          /**
           * Return the negative of this Duration.
           * @example Duration.fromObject({ hours: 1, seconds: 30 }).negate().toObject() //=> { hours: -1, seconds: -30 }
           * @return {Duration}
           */

        }, {
          key: 'negate',
          value: function negate() {
            if (!this.isValid) return this;
            var negated = {};
            var _iteratorNormalCompletion4 = true;
            var _didIteratorError4 = false;
            var _iteratorError4 = undefined;

            try {
              for (var _iterator4 = Object.keys(this.values)[Symbol.iterator](), _step4; !(_iteratorNormalCompletion4 = (_step4 = _iterator4.next()).done); _iteratorNormalCompletion4 = true) {
                var k = _step4.value;

                negated[k] = -this.values[k];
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

            return clone$1(this, { values: negated }, true);
          }

          /**
           * Get the years.
           * @return {number}
           */

        }, {
          key: 'equals',

          /**
           * Equality check
           * Two Durations are equal iff they have the same units and the same values for each unit.
           * @param {Duration} other
           * @return {boolean}
           */
          value: function equals(other) {
            if (!this.isValid || !other.isValid) {
              return false;
            }

            if (!this.loc.equals(other.loc)) {
              return false;
            }

            var _iteratorNormalCompletion5 = true;
            var _didIteratorError5 = false;
            var _iteratorError5 = undefined;

            try {
              for (var _iterator5 = orderedUnits$1[Symbol.iterator](), _step5; !(_iteratorNormalCompletion5 = (_step5 = _iterator5.next()).done); _iteratorNormalCompletion5 = true) {
                var u = _step5.value;

                if (this.values[u] !== other.values[u]) {
                  return false;
                }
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

            return true;
          }
        }, {
          key: 'locale',

          /**
           * Get  the locale of a Duration, such 'en-GB'
           * @return {string}
           */
          get: function get$$1() {
            return this.loc.locale;
          }

          /**
           * Get the numbering system of a Duration, such 'beng'. The numbering system is used when formatting the Duration
           *
           * @return {string}
           */

        }, {
          key: 'numberingSystem',
          get: function get$$1() {
            return this.loc.numberingSystem;
          }
        }, {
          key: 'years',
          get: function get$$1() {
            return this.isValid ? this.values.years || 0 : NaN;
          }

          /**
           * Get the months.
           * @return {number}
           */

        }, {
          key: 'months',
          get: function get$$1() {
            return this.isValid ? this.values.months || 0 : NaN;
          }

          /**
           * Get the weeks
           * @return {number}
           */

        }, {
          key: 'weeks',
          get: function get$$1() {
            return this.isValid ? this.values.weeks || 0 : NaN;
          }

          /**
           * Get the days.
           * @return {number}
           */

        }, {
          key: 'days',
          get: function get$$1() {
            return this.isValid ? this.values.days || 0 : NaN;
          }

          /**
           * Get the hours.
           * @return {number}
           */

        }, {
          key: 'hours',
          get: function get$$1() {
            return this.isValid ? this.values.hours || 0 : NaN;
          }

          /**
           * Get the minutes.
           * @return {number}
           */

        }, {
          key: 'minutes',
          get: function get$$1() {
            return this.isValid ? this.values.minutes || 0 : NaN;
          }

          /**
           * Get the seconds.
           * @return {number}
           */

        }, {
          key: 'seconds',
          get: function get$$1() {
            return this.isValid ? this.values.seconds || 0 : NaN;
          }

          /**
           * Get the milliseconds.
           * @return {number}
           */

        }, {
          key: 'milliseconds',
          get: function get$$1() {
            return this.isValid ? this.values.milliseconds || 0 : NaN;
          }

          /**
           * Returns whether the Duration is invalid. Invalid durations are returned by diff operations
           * on invalid DateTimes or Intervals.
           * @return {boolean}
           */

        }, {
          key: 'isValid',
          get: function get$$1() {
            return this.invalidReason === null;
          }

          /**
           * Returns an explanation of why this Duration became invalid, or null if the Duration is valid
           * @return {string}
           */

        }, {
          key: 'invalidReason',
          get: function get$$1() {
            return this.invalid;
          }
        }], [{
          key: 'fromMillis',
          value: function fromMillis(count, opts) {
            return Duration.fromObject(Object.assign({ milliseconds: count }, opts));
          }

          /**
           * Create an DateTime from a Javascript object with keys like 'years' and 'hours'.
           * @param {Object} obj - the object to create the DateTime from
           * @param {number} obj.years
           * @param {number} obj.months
           * @param {number} obj.weeks
           * @param {number} obj.days
           * @param {number} obj.hours
           * @param {number} obj.minutes
           * @param {number} obj.seconds
           * @param {number} obj.milliseconds
           * @param {string} [obj.locale='en-US'] - the locale to use
           * @param {string} obj.numberingSystem - the numbering system to use
           * @param {string} [obj.conversionAccuracy='casual'] - the conversion system to use
           * @return {Duration}
           */

        }, {
          key: 'fromObject',
          value: function fromObject(obj) {
            return new Duration({
              values: Util.normalizeObject(obj, Duration.normalizeUnit, true),
              loc: Locale.fromObject(obj),
              conversionAccuracy: obj.conversionAccuracy
            });
          }

          /**
           * Create a DateTime from an ISO 8601 duration string.
           * @param {string} text - text to parse
           * @param {Object} opts - options for parsing
           * @param {string} [obj.locale='en-US'] - the locale to use
           * @param {string} obj.numberingSystem - the numbering system to use
           * @param {string} [obj.conversionAccuracy='casual'] - the conversion system to use
           * @see https://en.wikipedia.org/wiki/ISO_8601#Durations
           * @example Duration.fromISO('P3Y6M4DT12H30M5S').toObject() //=> { years: 3, months: 6, day: 4, hours: 12, minutes: 30, seconds: 5 }
           * @example Duration.fromISO('PT23H').toObject() //=> { hours: 23 }
           * @example Duration.fromISO('P5Y3M').toObject() //=> { years: 5, months: 3 }
           * @return {Duration}
           */

        }, {
          key: 'fromISO',
          value: function fromISO(text, opts) {
            var obj = Object.assign(RegexParser.parseISODuration(text), opts);
            return Duration.fromObject(obj);
          }

          /**
           * Create an invalid Duration.
           * @param {string} reason - reason this is invalid
           * @return {Duration}
           */

        }, {
          key: 'invalid',
          value: function invalid(reason) {
            if (!reason) {
              throw new InvalidArgumentError('need to specify a reason the DateTime is invalid');
            }
            if (Settings.throwOnInvalid) {
              throw new InvalidDurationError(reason);
            } else {
              return new Duration({ invalidReason: reason });
            }
          }

          /**
           * @private
           */

        }, {
          key: 'normalizeUnit',
          value: function normalizeUnit(unit) {
            var ignoreUnknown = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : false;

            var normalized = {
              year: 'years',
              years: 'years',
              month: 'months',
              months: 'months',
              week: 'weeks',
              weeks: 'weeks',
              day: 'days',
              days: 'days',
              hour: 'hours',
              hours: 'hours',
              minute: 'minutes',
              minutes: 'minutes',
              second: 'seconds',
              seconds: 'seconds',
              millisecond: 'milliseconds',
              milliseconds: 'milliseconds'
            }[unit ? unit.toLowerCase() : unit];

            if (!ignoreUnknown && !normalized) throw new InvalidUnitError(unit);

            return normalized;
          }
        }]);
        return Duration;
      }();

      var INVALID$2 = 'Invalid Interval';

      // checks if the start is equal to or before the end
      function validateStartEnd(start, end) {
        return !!start && !!end && start.isValid && end.isValid && start <= end;
      }

      /**
       * An Interval object represents a half-open interval of time, where each endpoint is a {@link DateTime}. Conceptually, it's a container for those two endpoints, accompanied by methods for creating, parsing, interrogating, comparing, transforming, and formatting them.
       *
       * Here is a brief overview of the most commonly used methods and getters in Interval:
       *
       * * **Creation** To create an Interval, use {@link fromDateTimes}, {@link after}, {@link before}, or {@link fromISO}.
       * * **Accessors** Use {@link start} and {@link end} to get the start and end.
       * * **Interrogation** To analyze the Interval, use {@link count}, {@link length}, {@link hasSame}, {@link contains}, {@link isAfter}, or {@link isBefore}.
       * * **Transformation** To create other Intervals out of this one, use {@link set}, {@link splitAt}, {@link splitBy}, {@link divideEqually}, {@link merge}, {@link xor}, {@link union}, {@link intersection}, or {@link difference}.
       * * **Comparison** To compare this Interval to another one, use {@link equals}, {@link overlaps}, {@link abutsStart}, {@link abutsEnd}, {@link engulfs}
       * * **Output*** To convert the Interval into other representations, see {@link toString}, {@link toISO}, {@link toFormat}, and {@link toDuration}.
       */
      var Interval = function () {
        /**
         * @private
         */
        function Interval(config) {
          classCallCheck(this, Interval);

          /**
           * @access private
           */
          this.s = config.start;
          /**
           * @access private
           */
          this.e = config.end;
          /**
           * @access private
           */
          this.invalid = config.invalidReason || null;
        }

        /**
         * Create an invalid Interval.
         * @return {Interval}
         */

        createClass(Interval, [{
          key: 'length',

          /**
           * Returns the length of the Interval in the specified unit.
           * @param {string} unit - the unit (such as 'hours' or 'days') to return the length in.
           * @return {number}
           */
          value: function length() {
            var unit = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 'milliseconds';

            return this.isValid ? this.toDuration.apply(this, [unit]).get(unit) : NaN;
          }

          /**
           * Returns the count of minutes, hours, days, months, or years included in the Interval, even in part.
           * Unlike {@link length} this counts sections of the calendar, not periods of time, e.g. specifying 'day'
           * asks 'what dates are included in this interval?', not 'how many days long is this interval?'
           * @param {string} [unit='milliseconds'] - the unit of time to count.
           * @return {number}
           */

        }, {
          key: 'count',
          value: function count() {
            var unit = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 'milliseconds';

            if (!this.isValid) return NaN;
            var start = this.start.startOf(unit),
                end = this.end.startOf(unit);
            return Math.floor(end.diff(start, unit).get(unit)) + 1;
          }

          /**
           * Returns whether this Interval's start and end are both in the same unit of time
           * @param {string} unit - the unit of time to check sameness on
           * @return {boolean}
           */

        }, {
          key: 'hasSame',
          value: function hasSame(unit) {
            return this.isValid ? this.e.minus(1).hasSame(this.s, unit) : false;
          }

          /**
           * Return whether this Interval has the same start and end DateTimes.
           * @return {boolean}
           */

        }, {
          key: 'isEmpty',
          value: function isEmpty() {
            return this.s.valueOf() === this.e.valueOf();
          }

          /**
           * Return whether this Interval's start is after the specified DateTime.
           * @param {DateTime} dateTime
           * @return {boolean}
           */

        }, {
          key: 'isAfter',
          value: function isAfter(dateTime) {
            if (!this.isValid) return false;
            return this.s > dateTime;
          }

          /**
           * Return whether this Interval's end is before the specified DateTime.
           * @param {Datetime} dateTime
           * @return {boolean}
           */

        }, {
          key: 'isBefore',
          value: function isBefore(dateTime) {
            if (!this.isValid) return false;
            return this.e.plus(1) < dateTime;
          }

          /**
           * Return whether this Interval contains the specified DateTime.
           * @param {DateTime} dateTime
           * @return {boolean}
           */

        }, {
          key: 'contains',
          value: function contains(dateTime) {
            if (!this.isValid) return false;
            return this.s <= dateTime && this.e > dateTime;
          }

          /**
           * "Sets" the start and/or end dates. Returns a newly-constructed Interval.
           * @param {object} values - the values to set
           * @param {DateTime} values.start - the starting DateTime
           * @param {DateTime} values.end - the ending DateTime
           * @return {Interval}
           */

        }, {
          key: 'set',
          value: function set$$1() {
            var _ref = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {},
                start = _ref.start,
                end = _ref.end;

            if (!this.isValid) return this;
            return Interval.fromDateTimes(start || this.s, end || this.e);
          }

          /**
           * Split this Interval at each of the specified DateTimes
           * @param {...DateTimes} dateTimes - the unit of time to count.
           * @return {[Interval]}
           */

        }, {
          key: 'splitAt',
          value: function splitAt() {
            if (!this.isValid) return [];

            for (var _len = arguments.length, dateTimes = Array(_len), _key = 0; _key < _len; _key++) {
              dateTimes[_key] = arguments[_key];
            }

            var sorted = dateTimes.map(Util.friendlyDateTime).sort(),
                results = [];
            var s = this.s,
                i = 0;

            while (s < this.e) {
              var added = sorted[i] || this.e,
                  next = +added > +this.e ? this.e : added;
              results.push(Interval.fromDateTimes(s, next));
              s = next;
              i += 1;
            }

            return results;
          }

          /**
           * Split this Interval into smaller Intervals, each of the specified length.
           * Left over time is grouped into a smaller interval
           * @param {Duration|number|object} duration - The length of each resulting interval.
           * @return {[Interval]}
           */

        }, {
          key: 'splitBy',
          value: function splitBy(duration) {
            if (!this.isValid) return [];
            var dur = Util.friendlyDuration(duration),
                results = [];
            var s = this.s,
                added = void 0,
                next = void 0;

            while (s < this.e) {
              added = s.plus(dur);
              next = +added > +this.e ? this.e : added;
              results.push(Interval.fromDateTimes(s, next));
              s = next;
            }

            return results;
          }

          /**
           * Split this Interval into the specified number of smaller intervals.
           * @param {number} numberOfParts - The number of Intervals to divide the Interval into.
           * @return {[Interval]}
           */

        }, {
          key: 'divideEqually',
          value: function divideEqually(numberOfParts) {
            if (!this.isValid) return [];
            return this.splitBy(this.length() / numberOfParts).slice(0, numberOfParts);
          }

          /**
           * Return whether this Interval overlaps with the specified Interval
           * @param {Interval} other
           * @return {boolean}
           */

        }, {
          key: 'overlaps',
          value: function overlaps(other) {
            return this.e > other.s && this.s < other.e;
          }

          /**
           * Return whether this Interval's end is adjacent to the specified Interval's start.
           * @param {Interval} other
           * @return {boolean}
           */

        }, {
          key: 'abutsStart',
          value: function abutsStart(other) {
            if (!this.isValid) return false;
            return +this.e === +other.s;
          }

          /**
           * Return whether this Interval's start is adjacent to the specified Interval's end.
           * @param {Interval} other
           * @return {boolean}
           */

        }, {
          key: 'abutsEnd',
          value: function abutsEnd(other) {
            if (!this.isValid) return false;
            return +other.e === +this.s;
          }

          /**
           * Return whether this Interval engulfs the start and end of the specified Interval.
           * @param {Interval} other
           * @return {boolean}
           */

        }, {
          key: 'engulfs',
          value: function engulfs(other) {
            if (!this.isValid) return false;
            return this.s <= other.s && this.e >= other.e;
          }

          /**
           * Return whether this Interval has the same start and end as the specified Interval.
           * @param {Interval} other
           * @return {boolean}
           */

        }, {
          key: 'equals',
          value: function equals(other) {
            return this.s.equals(other.s) && this.e.equals(other.e);
          }

          /**
           * Return an Interval representing the intersection of this Interval and the specified Interval.
           * Specifically, the resulting Interval has the maximum start time and the minimum end time of the two Intervals.
           * @param {Interval} other
           * @return {Interval}
           */

        }, {
          key: 'intersection',
          value: function intersection(other) {
            if (!this.isValid) return this;
            var s = this.s > other.s ? this.s : other.s,
                e = this.e < other.e ? this.e : other.e;

            if (s > e) {
              return null;
            } else {
              return Interval.fromDateTimes(s, e);
            }
          }

          /**
           * Return an Interval representing the union of this Interval and the specified Interval.
           * Specifically, the resulting Interval has the minimum start time and the maximum end time of the two Intervals.
           * @param {Interval} other
           * @return {Interval}
           */

        }, {
          key: 'union',
          value: function union(other) {
            if (!this.isValid) return this;
            var s = this.s < other.s ? this.s : other.s,
                e = this.e > other.e ? this.e : other.e;
            return Interval.fromDateTimes(s, e);
          }

          /**
           * Merge an array of Intervals into a equivalent minimal set of Intervals.
           * Combines overlapping and adjacent Intervals.
           * @param {[Interval]} intervals
           * @return {[Interval]}
           */

        }, {
          key: 'difference',

          /**
           * Return an Interval representing the span of time in this Interval that doesn't overlap with any of the specified Intervals.
           * @param {...Interval} intervals
           * @return {Interval}
           */
          value: function difference() {
            var _this = this;

            for (var _len2 = arguments.length, intervals = Array(_len2), _key2 = 0; _key2 < _len2; _key2++) {
              intervals[_key2] = arguments[_key2];
            }

            return Interval.xor([this].concat(intervals)).map(function (i) {
              return _this.intersection(i);
            }).filter(function (i) {
              return i && !i.isEmpty();
            });
          }

          /**
           * Returns a string representation of this Interval appropriate for debugging.
           * @return {string}
           */

        }, {
          key: 'toString',
          value: function toString() {
            if (!this.isValid) return INVALID$2;
            return '[' + this.s.toISO() + " \u2013 " + this.e.toISO() + ')';
          }

          /**
           * Returns a string representation of this Interval appropriate for the REPL.
           * @return {string}
           */

        }, {
          key: 'inspect',
          value: function inspect() {
            if (this.isValid) {
              return 'Interval {\n  start: ' + this.start.toISO() + ',\n  end: ' + this.end.toISO() + ',\n  zone:   ' + this.start.zone.name + ',\n  locale:   ' + this.start.locale + ' }';
            } else {
              return 'Interval { Invalid, reason: ' + this.invalidReason + ' }';
            }
          }

          /**
           * Returns an ISO 8601-compliant string representation of this Interval.
           * @see https://en.wikipedia.org/wiki/ISO_8601#Time_intervals
           * @param {object} opts - The same options as {@link DateTime.toISO}
           * @return {string}
           */

        }, {
          key: 'toISO',
          value: function toISO(opts) {
            if (!this.isValid) return INVALID$2;
            return this.s.toISO(opts) + '/' + this.e.toISO(opts);
          }

          /**
           * Returns a string representation of this Interval formatted according to the specified format string.
           * @param {string} dateFormat - the format string. This string formats the start and end time. See {@link DateTime.toFormat} for details.
           * @param {object} opts - options
           * @param {string} [opts.separator =  ' – '] - a separator to place between the start and end representations
           * @return {string}
           */

        }, {
          key: 'toFormat',
          value: function toFormat(dateFormat) {
            var _ref2 = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {},
                _ref2$separator = _ref2.separator,
                separator = _ref2$separator === undefined ? ' – ' : _ref2$separator;

            if (!this.isValid) return INVALID$2;
            return '' + this.s.toFormat(dateFormat) + separator + this.e.toFormat(dateFormat);
          }

          /**
           * Return a Duration representing the time spanned by this interval.
           * @param {string|string[]} [unit=['milliseconds']] - the unit or units (such as 'hours' or 'days') to include in the duration.
           * @param {Object} opts - options that affect the creation of the Duration
           * @param {string} [opts.conversionAccuracy='casual'] - the conversion system to use
           * @example Interval.fromDateTimes(dt1, dt2).toDuration().toObject() //=> { milliseconds: 88489257 }
           * @example Interval.fromDateTimes(dt1, dt2).toDuration('days').toObject() //=> { days: 1.0241812152777778 }
           * @example Interval.fromDateTimes(dt1, dt2).toDuration(['hours', 'minutes']).toObject() //=> { hours: 24, minutes: 34.82095 }
           * @example Interval.fromDateTimes(dt1, dt2).toDuration(['hours', 'minutes', 'seconds']).toObject() //=> { hours: 24, minutes: 34, seconds: 49.257 }
           * @example Interval.fromDateTimes(dt1, dt2).toDuration('seconds').toObject() //=> { seconds: 88489.257 }
           * @return {Duration}
           */

        }, {
          key: 'toDuration',
          value: function toDuration(unit, opts) {
            if (!this.isValid) {
              return Duration.invalid(this.invalidReason);
            }
            return this.e.diff(this.s, unit, opts);
          }
        }, {
          key: 'start',

          /**
           * Returns the start of the Interval
           * @return {DateTime}
           */
          get: function get$$1() {
            return this.isValid ? this.s : null;
          }

          /**
           * Returns the end of the Interval
           * @return {DateTime}
           */

        }, {
          key: 'end',
          get: function get$$1() {
            return this.isValid ? this.e : null;
          }

          /**
           * Returns whether this Interval's end is at least its start, i.e. that the Interval isn't 'backwards'.
           * @return {boolean}
           */

        }, {
          key: 'isValid',
          get: function get$$1() {
            return this.invalidReason === null;
          }

          /**
           * Returns an explanation of why this Interval became invalid, or null if the Interval is valid
           * @return {string}
           */

        }, {
          key: 'invalidReason',
          get: function get$$1() {
            return this.invalid;
          }
        }], [{
          key: 'invalid',
          value: function invalid(reason) {
            if (!reason) {
              throw new InvalidArgumentError('need to specify a reason the DateTime is invalid');
            }
            if (Settings.throwOnInvalid) {
              throw new InvalidIntervalError(reason);
            } else {
              return new Interval({ invalidReason: reason });
            }
          }

          /**
           * Create an Interval from a start DateTime and an end DateTime. Inclusive of the start but not the end.
           * @param {DateTime|object|Date} start
           * @param {DateTime|object|Date} end
           * @return {Interval}
           */

        }, {
          key: 'fromDateTimes',
          value: function fromDateTimes(start, end) {
            var builtStart = Util.friendlyDateTime(start),
                builtEnd = Util.friendlyDateTime(end);

            return new Interval({
              start: builtStart,
              end: builtEnd,
              invalidReason: validateStartEnd(builtStart, builtEnd) ? null : 'invalid endpoints'
            });
          }

          /**
           * Create an Interval from a start DateTime and a Duration to extend to.
           * @param {DateTime|object|Date} start
           * @param {Duration|number|object} duration - the length of the Interval.
           * @return {Interval}
           */

        }, {
          key: 'after',
          value: function after(start, duration) {
            var dur = Util.friendlyDuration(duration),
                dt = Util.friendlyDateTime(start);
            return Interval.fromDateTimes(dt, dt.plus(dur));
          }

          /**
           * Create an Interval from an end DateTime and a Duration to extend backwards to.
           * @param {DateTime|object|Date} end
           * @param {Duration|number|object} duration - the length of the Interval.
           * @return {Interval}
           */

        }, {
          key: 'before',
          value: function before(end, duration) {
            var dur = Util.friendlyDuration(duration),
                dt = Util.friendlyDateTime(end);
            return Interval.fromDateTimes(dt.minus(dur), dt);
          }

          /**
           * Create an Interval from an ISO 8601 string
           * @param {string} string - the ISO string to parse
           * @param {object} opts - options to pass {@see DateTime.fromISO}
           * @return {Interval}
           */

        }, {
          key: 'fromISO',
          value: function fromISO(string, opts) {
            if (string) {
              var _string$split = string.split(/\//),
                  _string$split2 = slicedToArray(_string$split, 2),
                  s = _string$split2[0],
                  e = _string$split2[1];

              if (s && e) {
                return Interval.fromDateTimes(DateTime.fromISO(s, opts), DateTime.fromISO(e, opts));
              }
            }
            return Interval.invalid('invalid ISO format');
          }
        }, {
          key: 'merge',
          value: function merge(intervals) {
            var _intervals$sort$reduc = intervals.sort(function (a, b) {
              return a.s - b.s;
            }).reduce(function (_ref3, item) {
              var _ref4 = slicedToArray(_ref3, 2),
                  sofar = _ref4[0],
                  current = _ref4[1];

              if (!current) {
                return [sofar, item];
              } else if (current.overlaps(item) || current.abutsStart(item)) {
                return [sofar, current.union(item)];
              } else {
                return [sofar.concat([current]), item];
              }
            }, [[], null]),
                _intervals$sort$reduc2 = slicedToArray(_intervals$sort$reduc, 2),
                found = _intervals$sort$reduc2[0],
                final = _intervals$sort$reduc2[1];

            if (final) {
              found.push(final);
            }
            return found;
          }

          /**
           * Return an array of Intervals representing the spans of time that only appear in one of the specified Intervals.
           * @param {[Interval]} intervals
           * @return {[Interval]}
           */

        }, {
          key: 'xor',
          value: function xor(intervals) {
            var _Array$prototype;

            var start = null,
                currentCount = 0;
            var results = [],
                ends = intervals.map(function (i) {
              return [{ time: i.s, type: 's' }, { time: i.e, type: 'e' }];
            }),
                flattened = (_Array$prototype = Array.prototype).concat.apply(_Array$prototype, toConsumableArray(ends)),
                arr = flattened.sort(function (a, b) {
              return a.time - b.time;
            });

            var _iteratorNormalCompletion = true;
            var _didIteratorError = false;
            var _iteratorError = undefined;

            try {
              for (var _iterator = arr[Symbol.iterator](), _step; !(_iteratorNormalCompletion = (_step = _iterator.next()).done); _iteratorNormalCompletion = true) {
                var i = _step.value;

                currentCount += i.type === 's' ? 1 : -1;

                if (currentCount === 1) {
                  start = i.time;
                } else {
                  if (start && +start !== +i.time) {
                    results.push(Interval.fromDateTimes(start, i.time));
                  }

                  start = null;
                }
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

            return Interval.merge(results);
          }
        }]);
        return Interval;
      }();

      /**
       * The Info class contains static methods for retrieving general time and date related data. For example, it has methods for finding out if a time zone has a DST, for listing the months in any supported locale, and for discovering which of Luxon features are available in the current environment.
       */
      var Info = function () {
        function Info() {
          classCallCheck(this, Info);
        }

        createClass(Info, null, [{
          key: 'hasDST',

          /**
           * Return whether the specified zone contains a DST.
           * @param {string|Zone} [zone='local'] - Zone to check. Defaults to the environment's local zone.
           * @return {boolean}
           */
          value: function hasDST() {
            var zone = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : Settings.defaultZone;

            var proto = DateTime.local().setZone(zone).set({ month: 12 });

            return !zone.universal && proto.offset !== proto.set({ month: 6 }).offset;
          }

          /**
           * Return an array of standalone month names.
           * @see https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/DateTimeFormat
           * @param {string} [length='long'] - the length of the month representation, such as "numeric", "2-digit", "narrow", "short", "long"
           * @param {object} opts - options
           * @param {string} [opts.locale] - the locale code
           * @param {string} [opts.numberingSystem=null] - the numbering system
           * @param {string} [opts.outputCalendar='gregory'] - the calendar
           * @example Info.months()[0] //=> 'January'
           * @example Info.months('short')[0] //=> 'Jan'
           * @example Info.months('numeric')[0] //=> '1'
           * @example Info.months('short', { locale: 'fr-CA' } )[0] //=> 'janv.'
           * @example Info.months('numeric', { locale: 'ar' })[0] //=> '١'
           * @example Info.months('long', { outputCalendar: 'islamic' })[0] //=> 'Rabiʻ I'
           * @return {[string]}
           */

        }, {
          key: 'months',
          value: function months() {
            var length = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 'long';

            var _ref = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {},
                _ref$locale = _ref.locale,
                locale = _ref$locale === undefined ? null : _ref$locale,
                _ref$numberingSystem = _ref.numberingSystem,
                numberingSystem = _ref$numberingSystem === undefined ? null : _ref$numberingSystem,
                _ref$outputCalendar = _ref.outputCalendar,
                outputCalendar = _ref$outputCalendar === undefined ? 'gregory' : _ref$outputCalendar;

            return Locale.create(locale, numberingSystem, outputCalendar).months(length);
          }

          /**
           * Return an array of format month names.
           * Format months differ from standalone months in that they're meant to appear next to the day of the month. In some languages, that
           * changes the string.
           * See {@link months}
           * @param {string} [length='long'] - the length of the month representation, such as "numeric", "2-digit", "narrow", "short", "long"
           * @param {object} opts - options
           * @param {string} [opts.locale] - the locale code
           * @param {string} [opts.numbering=null] - the numbering system
           * @param {string} [opts.outputCalendar='gregory'] - the calendar
           * @return {[string]}
           */

        }, {
          key: 'monthsFormat',
          value: function monthsFormat() {
            var length = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 'long';

            var _ref2 = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {},
                _ref2$locale = _ref2.locale,
                locale = _ref2$locale === undefined ? null : _ref2$locale,
                _ref2$numberingSystem = _ref2.numberingSystem,
                numberingSystem = _ref2$numberingSystem === undefined ? null : _ref2$numberingSystem,
                _ref2$outputCalendar = _ref2.outputCalendar,
                outputCalendar = _ref2$outputCalendar === undefined ? 'gregory' : _ref2$outputCalendar;

            return Locale.create(locale, numberingSystem, outputCalendar).months(length, true);
          }

          /**
           * Return an array of standalone week names.
           * @see https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/DateTimeFormat
           * @param {string} [length='long'] - the length of the month representation, such as "narrow", "short", "long".
           * @param {object} opts - options
           * @param {string} [opts.locale] - the locale code
           * @param {string} [opts.numbering=null] - the numbering system
           * @param {string} [opts.outputCalendar='gregory'] - the calendar
           * @example Info.weekdays()[0] //=> 'Monday'
           * @example Info.weekdays('short')[0] //=> 'Mon'
           * @example Info.weekdays('short', { locale: 'fr-CA' })[0] //=> 'lun.'
           * @example Info.weekdays('short', { locale: 'ar' })[0] //=> 'الاثنين'
           * @return {[string]}
           */

        }, {
          key: 'weekdays',
          value: function weekdays() {
            var length = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 'long';

            var _ref3 = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {},
                _ref3$locale = _ref3.locale,
                locale = _ref3$locale === undefined ? null : _ref3$locale,
                _ref3$numberingSystem = _ref3.numberingSystem,
                numberingSystem = _ref3$numberingSystem === undefined ? null : _ref3$numberingSystem;

            return Locale.create(locale, numberingSystem, null).weekdays(length);
          }

          /**
           * Return an array of format week names.
           * Format weekdays differ from standalone weekdays in that they're meant to appear next to more date information. In some languages, that
           * changes the string.
           * See {@link weekdays}
           * @param {string} [length='long'] - the length of the month representation, such as "narrow", "short", "long".
           * @param {object} opts - options
           * @param {string} [opts.locale=null] - the locale code
           * @param {string} [opts.numbering=null] - the numbering system
           * @param {string} [opts.outputCalendar='gregory'] - the calendar
           * @return {[string]}
           */

        }, {
          key: 'weekdaysFormat',
          value: function weekdaysFormat() {
            var length = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 'long';

            var _ref4 = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {},
                _ref4$locale = _ref4.locale,
                locale = _ref4$locale === undefined ? null : _ref4$locale,
                _ref4$numberingSystem = _ref4.numberingSystem,
                numberingSystem = _ref4$numberingSystem === undefined ? null : _ref4$numberingSystem;

            return Locale.create(locale, numberingSystem, null).weekdays(length, true);
          }

          /**
           * Return an array of meridiems.
           * @param {object} opts - options
           * @param {string} [opts.locale] - the locale code
           * @example Info.meridiems() //=> [ 'AM', 'PM' ]
           * @example Info.meridiems({ locale: 'de' }) //=> [ 'vorm.', 'nachm.' ]
           * @return {[string]}
           */

        }, {
          key: 'meridiems',
          value: function meridiems() {
            var _ref5 = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {},
                _ref5$locale = _ref5.locale,
                locale = _ref5$locale === undefined ? null : _ref5$locale;

            return Locale.create(locale).meridiems();
          }

          /**
           * Return an array of eras, such as ['BC', 'AD']. The locale can be specified, but the calendar system is always Gregorian.
           * @param {string} [length='short'] - the length of the era representation, such as "short" or "long".
           * @param {object} opts - options
           * @param {string} [opts.locale] - the locale code
           * @example Info.eras() //=> [ 'BC', 'AD' ]
           * @example Info.eras('long') //=> [ 'Before Christ', 'Anno Domini' ]
           * @example Info.eras('long', { locale: 'fr' }) //=> [ 'avant Jésus-Christ', 'après Jésus-Christ' ]
           * @return {[string]}
           */

        }, {
          key: 'eras',
          value: function eras() {
            var length = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 'short';

            var _ref6 = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {},
                _ref6$locale = _ref6.locale,
                locale = _ref6$locale === undefined ? null : _ref6$locale;

            return Locale.create(locale, null, 'gregory').eras(length);
          }

          /**
           * Return the set of available features in this environment.
           * Some features of Luxon are not available in all environments. For example, on older browsers, timezone support is not available. Use this function to figure out if that's the case.
           * Keys:
           * * `timezones`: whether this environment supports IANA timezones
           * * `intlTokens`: whether this environment supports internationalized token-based formatting/parsing
           * * `intl`: whether this environment supports general internationalization
           * @example Info.feature() //=> { intl: true, intlTokens: false, timezones: true }
           * @return {object}
           */

        }, {
          key: 'features',
          value: function features() {
            var intl = false,
                intlTokens = false,
                zones = false;

            if (Util.hasIntl()) {
              intl = true;
              intlTokens = Util.hasFormatToParts();

              try {
                zones = new Intl.DateTimeFormat('en', { timeZone: 'America/New_York' }).resolvedOptions().timeZone === 'America/New_York';
              } catch (e) {
                zones = false;
              }
            }

            return { intl: intl, intlTokens: intlTokens, zones: zones };
          }
        }]);
        return Info;
      }();

      var MISSING_FTP = 'missing Intl.DateTimeFormat.formatToParts support';

      function intUnit(regex) {
        var post = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : function (i) {
          return i;
        };

        return { regex: regex, deser: function deser(_ref) {
            var _ref2 = slicedToArray(_ref, 1),
                s = _ref2[0];

            return post(parseInt(s));
          } };
      }

      function fixListRegex(s) {
        // make dots optional and also make them literal
        return s.replace(/\./, '\\.?');
      }

      function stripInsensitivities(s) {
        return s.replace(/\./, '').toLowerCase();
      }

      function oneOf(strings, startIndex) {
        if (strings === null) {
          return null;
        } else {
          return {
            regex: RegExp(strings.map(fixListRegex).join('|')),
            deser: function deser(_ref3) {
              var _ref4 = slicedToArray(_ref3, 1),
                  s = _ref4[0];

              return strings.findIndex(function (i) {
                return stripInsensitivities(s) === stripInsensitivities(i);
              }) + startIndex;
            }
          };
        }
      }

      function offset(regex, groups) {
        return { regex: regex, deser: function deser(_ref5) {
            var _ref6 = slicedToArray(_ref5, 3),
                h = _ref6[1],
                m = _ref6[2];

            return Util.signedOffset(h, m);
          }, groups: groups };
      }

      function simple(regex) {
        return { regex: regex, deser: function deser(_ref7) {
            var _ref8 = slicedToArray(_ref7, 1),
                s = _ref8[0];

            return s;
          } };
      }

      function unitForToken(token, loc) {
        var one = /\d/,
            two = /\d{2}/,
            three = /\d{3}/,
            four = /\d{4}/,
            oneOrTwo = /\d{1,2}/,
            oneToThree = /\d{1,3}/,
            twoToFour = /\d{2,4}/,
            literal = function literal(t) {
          return { regex: RegExp(t.val), deser: function deser(_ref9) {
              var _ref10 = slicedToArray(_ref9, 1),
                  s = _ref10[0];

              return s;
            }, literal: true };
        },
            unitate = function unitate(t) {
          if (token.literal) {
            return literal(t);
          }
          switch (t.val) {
            // era
            case 'G':
              return oneOf(loc.eras('short', false), 0);
            case 'GG':
              return oneOf(loc.eras('long', false), 0);
            // years
            case 'y':
              return intUnit(/\d{1,6}/);
            case 'yy':
              return intUnit(twoToFour, Util.untruncateYear);
            case 'yyyy':
              return intUnit(four);
            case 'yyyyy':
              return intUnit(/\d{4,6}/);
            case 'yyyyyy':
              return intUnit(/\d{6}/);
            // months
            case 'M':
              return intUnit(oneOrTwo);
            case 'MM':
              return intUnit(two);
            case 'MMM':
              return oneOf(loc.months('short', false, false), 1);
            case 'MMMM':
              return oneOf(loc.months('long', false, false), 1);
            case 'L':
              return intUnit(oneOrTwo);
            case 'LL':
              return intUnit(two);
            case 'LLL':
              return oneOf(loc.months('short', true, false), 1);
            case 'LLLL':
              return oneOf(loc.months('long', true, false), 1);
            // dates
            case 'd':
              return intUnit(oneOrTwo);
            case 'dd':
              return intUnit(two);
            // ordinals
            case 'o':
              return intUnit(oneToThree);
            case 'ooo':
              return intUnit(three);
            // time
            case 'HH':
              return intUnit(two);
            case 'H':
              return intUnit(oneOrTwo);
            case 'hh':
              return intUnit(two);
            case 'h':
              return intUnit(oneOrTwo);
            case 'mm':
              return intUnit(two);
            case 'm':
              return intUnit(oneOrTwo);
            case 's':
              return intUnit(oneOrTwo);
            case 'ss':
              return intUnit(two);
            case 'S':
              return intUnit(oneToThree);
            case 'SSS':
              return intUnit(three);
            case 'u':
              return simple(/\d{1,9}/);
            // meridiem
            case 'a':
              return oneOf(loc.meridiems(), 0);
            // weekYear (k)
            case 'kkkk':
              return intUnit(four);
            case 'kk':
              return intUnit(twoToFour, Util.untruncateYear);
            // weekNumber (W)
            case 'W':
              return intUnit(oneOrTwo);
            case 'WW':
              return intUnit(two);
            // weekdays
            case 'E':
            case 'c':
              return intUnit(one);
            case 'EEE':
              return oneOf(loc.weekdays('short', false, false), 1);
            case 'EEEE':
              return oneOf(loc.weekdays('long', false, false), 1);
            case 'ccc':
              return oneOf(loc.weekdays('short', true, false), 1);
            case 'cccc':
              return oneOf(loc.weekdays('long', true, false), 1);
            // offset/zone
            case 'Z':
            case 'ZZ':
              return offset(/([+-]\d{1,2})(?::(\d{2}))?/, 2);
            case 'ZZZ':
              return offset(/([+-]\d{1,2})(\d{2})?/, 2);
            // we don't support ZZZZ (PST) or ZZZZZ (Pacific Standard Time) in parsing
            // because we don't have any way to figure out what they are
            case 'z':
              return simple(/[A-Za-z_]{1,256}\/[A-Za-z_]{1,256}/);
            default:
              return literal(t);
          }
        };

        var unit = unitate(token) || {
          invalidReason: MISSING_FTP
        };

        unit.token = token;

        return unit;
      }

      function buildRegex(units) {
        var re = units.map(function (u) {
          return u.regex;
        }).reduce(function (f, r) {
          return f + '(' + r.source + ')';
        }, '');
        return ['^' + re + '$', units];
      }

      function match(input, regex, handlers) {
        var matches = input.match(regex);

        if (matches) {
          var all = {};
          var matchIndex = 1;
          for (var i in handlers) {
            if (handlers.hasOwnProperty(i)) {
              var h = handlers[i],
                  groups = h.groups ? h.groups + 1 : 1;
              if (!h.literal && h.token) {
                all[h.token.val[0]] = h.deser(matches.slice(matchIndex, matchIndex + groups));
              }
              matchIndex += groups;
            }
          }
          return [matches, all];
        } else {
          return [matches, {}];
        }
      }

      function dateTimeFromMatches(matches) {
        var toField = function toField(token) {
          switch (token) {
            case 'S':
              return 'millisecond';
            case 's':
              return 'second';
            case 'm':
              return 'minute';
            case 'h':
            case 'H':
              return 'hour';
            case 'd':
              return 'day';
            case 'o':
              return 'ordinal';
            case 'L':
            case 'M':
              return 'month';
            case 'y':
              return 'year';
            case 'E':
            case 'c':
              return 'weekday';
            case 'W':
              return 'weekNumber';
            case 'k':
              return 'weekYear';
            default:
              return null;
          }
        };

        var zone = void 0;
        if (!Util.isUndefined(matches.Z)) {
          zone = new FixedOffsetZone(matches.Z);
        } else if (!Util.isUndefined(matches.z)) {
          zone = new IANAZone(matches.z);
        } else {
          zone = null;
        }

        if (!Util.isUndefined(matches.h)) {
          if (matches.h < 12 && matches.a === 1) {
            matches.h += 12;
          } else if (matches.h === 12 && matches.a === 0) {
            matches.h = 0;
          }
        }

        if (matches.G === 0 && matches.y) {
          matches.y = -matches.y;
        }

        if (!Util.isUndefined(matches.u)) {
          matches.S = Util.parseMillis(matches.u);
        }

        var vals = Object.keys(matches).reduce(function (r, k) {
          var f = toField(k);
          if (f) {
            r[f] = matches[k];
          }

          return r;
        }, {});

        return [vals, zone];
      }

      /**
       * @private
       */

      var TokenParser = function () {
        function TokenParser(loc) {
          classCallCheck(this, TokenParser);

          this.loc = loc;
        }

        createClass(TokenParser, [{
          key: 'explainParse',
          value: function explainParse(input, format) {
            var _this = this;

            var tokens = Formatter.parseFormat(format),
                units = tokens.map(function (t) {
              return unitForToken(t, _this.loc);
            }),
                disqualifyingUnit = units.find(function (t) {
              return t.invalidReason;
            });

            if (disqualifyingUnit) {
              return { input: input, tokens: tokens, invalidReason: disqualifyingUnit.invalidReason };
            } else {
              var _buildRegex = buildRegex(units),
                  _buildRegex2 = slicedToArray(_buildRegex, 2),
                  regexString = _buildRegex2[0],
                  handlers = _buildRegex2[1],
                  regex = RegExp(regexString, 'i'),
                  _match = match(input, regex, handlers),
                  _match2 = slicedToArray(_match, 2),
                  rawMatches = _match2[0],
                  matches = _match2[1],
                  _ref11 = matches ? dateTimeFromMatches(matches) : [null, null],
                  _ref12 = slicedToArray(_ref11, 2),
                  result = _ref12[0],
                  zone = _ref12[1];

              return { input: input, tokens: tokens, regex: regex, rawMatches: rawMatches, matches: matches, result: result, zone: zone };
            }
          }
        }, {
          key: 'parseDateTime',
          value: function parseDateTime(input, format) {
            var _explainParse = this.explainParse(input, format),
                result = _explainParse.result,
                zone = _explainParse.zone,
                invalidReason = _explainParse.invalidReason;

            return [result, zone, invalidReason];
          }
        }]);
        return TokenParser;
      }();

      var nonLeapLadder = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
      var leapLadder = [0, 31, 60, 91, 121, 152, 182, 213, 244, 274, 305, 335];

      function dayOfWeek(year, month, day) {
        var js = new Date(Date.UTC(year, month - 1, day)).getUTCDay();
        return js === 0 ? 7 : js;
      }

      function lastWeekNumber(weekYear) {
        var p1 = (weekYear + Math.floor(weekYear / 4) - Math.floor(weekYear / 100) + Math.floor(weekYear / 400)) % 7,
            last = weekYear - 1,
            p2 = (last + Math.floor(last / 4) - Math.floor(last / 100) + Math.floor(last / 400)) % 7;
        return p1 === 4 || p2 === 3 ? 53 : 52;
      }

      function computeOrdinal(year, month, day) {
        return day + (Util.isLeapYear(year) ? leapLadder : nonLeapLadder)[month - 1];
      }

      function uncomputeOrdinal(year, ordinal) {
        var table = Util.isLeapYear(year) ? leapLadder : nonLeapLadder,
            month0 = table.findIndex(function (i) {
          return i < ordinal;
        }),
            day = ordinal - table[month0];
        return { month: month0 + 1, day: day };
      }

      /**
       * @private
       */

      var Conversions = function () {
        function Conversions() {
          classCallCheck(this, Conversions);
        }

        createClass(Conversions, null, [{
          key: 'gregorianToWeek',
          value: function gregorianToWeek(gregObj) {
            var year = gregObj.year,
                month = gregObj.month,
                day = gregObj.day,
                ordinal = computeOrdinal(year, month, day),
                weekday = dayOfWeek(year, month, day);

            var weekNumber = Math.floor((ordinal - weekday + 10) / 7),
                weekYear = void 0;

            if (weekNumber < 1) {
              weekYear = year - 1;
              weekNumber = lastWeekNumber(weekYear);
            } else if (weekNumber > lastWeekNumber(year)) {
              weekYear = year + 1;
              weekNumber = 1;
            } else {
              weekYear = year;
            }

            return Object.assign({ weekYear: weekYear, weekNumber: weekNumber, weekday: weekday }, Util.timeObject(gregObj));
          }
        }, {
          key: 'weekToGregorian',
          value: function weekToGregorian(weekData) {
            var weekYear = weekData.weekYear,
                weekNumber = weekData.weekNumber,
                weekday = weekData.weekday,
                weekdayOfJan4 = dayOfWeek(weekYear, 1, 4),
                daysInYear = Util.daysInYear(weekYear);

            var ordinal = weekNumber * 7 + weekday - weekdayOfJan4 - 3,
                year = void 0;

            if (ordinal < 1) {
              year = weekYear - 1;
              ordinal += Util.daysInYear(year);
            } else if (ordinal > daysInYear) {
              year = weekYear + 1;
              ordinal -= Util.daysInYear(year);
            } else {
              year = weekYear;
            }

            var _uncomputeOrdinal = uncomputeOrdinal(year, ordinal),
                month = _uncomputeOrdinal.month,
                day = _uncomputeOrdinal.day;

            return Object.assign({ year: year, month: month, day: day }, Util.timeObject(weekData));
          }
        }, {
          key: 'gregorianToOrdinal',
          value: function gregorianToOrdinal(gregData) {
            var year = gregData.year,
                month = gregData.month,
                day = gregData.day,
                ordinal = computeOrdinal(year, month, day);

            return Object.assign({ year: year, ordinal: ordinal }, Util.timeObject(gregData));
          }
        }, {
          key: 'ordinalToGregorian',
          value: function ordinalToGregorian(ordinalData) {
            var year = ordinalData.year,
                ordinal = ordinalData.ordinal,
                _uncomputeOrdinal2 = uncomputeOrdinal(year, ordinal),
                month = _uncomputeOrdinal2.month,
                day = _uncomputeOrdinal2.day;

            return Object.assign({ year: year, month: month, day: day }, Util.timeObject(ordinalData));
          }
        }, {
          key: 'hasInvalidWeekData',
          value: function hasInvalidWeekData(obj) {
            var validYear = Util.isNumber(obj.weekYear),
                validWeek = Util.numberBetween(obj.weekNumber, 1, lastWeekNumber(obj.weekYear)),
                validWeekday = Util.numberBetween(obj.weekday, 1, 7);

            if (!validYear) {
              return 'weekYear out of range';
            } else if (!validWeek) {
              return 'week out of range';
            } else if (!validWeekday) {
              return 'weekday out of range';
            } else return false;
          }
        }, {
          key: 'hasInvalidOrdinalData',
          value: function hasInvalidOrdinalData(obj) {
            var validYear = Util.isNumber(obj.year),
                validOrdinal = Util.numberBetween(obj.ordinal, 1, Util.daysInYear(obj.year));

            if (!validYear) {
              return 'year out of range';
            } else if (!validOrdinal) {
              return 'ordinal out of range';
            } else return false;
          }
        }, {
          key: 'hasInvalidGregorianData',
          value: function hasInvalidGregorianData(obj) {
            var validYear = Util.isNumber(obj.year),
                validMonth = Util.numberBetween(obj.month, 1, 12),
                validDay = Util.numberBetween(obj.day, 1, Util.daysInMonth(obj.year, obj.month));

            if (!validYear) {
              return 'year out of range';
            } else if (!validMonth) {
              return 'month out of range';
            } else if (!validDay) {
              return 'day out of range';
            } else return false;
          }
        }, {
          key: 'hasInvalidTimeData',
          value: function hasInvalidTimeData(obj) {
            var validHour = Util.numberBetween(obj.hour, 0, 23),
                validMinute = Util.numberBetween(obj.minute, 0, 59),
                validSecond = Util.numberBetween(obj.second, 0, 59),
                validMillisecond = Util.numberBetween(obj.millisecond, 0, 999);

            if (!validHour) {
              return 'hour out of range';
            } else if (!validMinute) {
              return 'minute out of range';
            } else if (!validSecond) {
              return 'second out of range';
            } else if (!validMillisecond) {
              return 'millisecond out of range';
            } else return false;
          }
        }]);
        return Conversions;
      }();

      var INVALID = 'Invalid DateTime';
      var INVALID_INPUT = 'invalid input';
      var UNSUPPORTED_ZONE = 'unsupported zone';
      var UNPARSABLE = 'unparsable';

      // we cache week data on the DT object and this intermediates the cache
      function possiblyCachedWeekData(dt) {
        if (dt.weekData === null) {
          dt.weekData = Conversions.gregorianToWeek(dt.c);
        }
        return dt.weekData;
      }

      // clone really means, "make a new object with these modifications". all "setters" really use this
      // to create a new object while only changing some of the properties
      function clone(inst, alts) {
        var current = {
          ts: inst.ts,
          zone: inst.zone,
          c: inst.c,
          o: inst.o,
          loc: inst.loc,
          invalidReason: inst.invalidReason
        };
        return new DateTime(Object.assign({}, current, alts, { old: current }));
      }

      // find the right offset a given local time. The o input is our guess, which determines which
      // offset we'll pick in ambiguous cases (e.g. there are two 3 AMs b/c Fallback DST)
      function fixOffset(localTS, o, tz) {
        // Our UTC time is just a guess because our offset is just a guess
        var utcGuess = localTS - o * 60 * 1000;

        // Test whether the zone matches the offset for this ts
        var o2 = tz.offset(utcGuess);

        // If so, offset didn't change and we're done
        if (o === o2) {
          return [utcGuess, o];
        }

        // If not, change the ts by the difference in the offset
        utcGuess -= (o2 - o) * 60 * 1000;

        // If that gives us the local time we want, we're done
        var o3 = tz.offset(utcGuess);
        if (o2 === o3) {
          return [utcGuess, o2];
        }

        // If it's different, we're in a hole time. The offset has changed, but the we don't adjust the time
        return [localTS - Math.min(o2, o3) * 60 * 1000, Math.max(o2, o3)];
      }

      // convert an epoch timestamp into a calendar object with the given offset
      function tsToObj(ts, offset) {
        ts += offset * 60 * 1000;

        var d = new Date(ts);

        return {
          year: d.getUTCFullYear(),
          month: d.getUTCMonth() + 1,
          day: d.getUTCDate(),
          hour: d.getUTCHours(),
          minute: d.getUTCMinutes(),
          second: d.getUTCSeconds(),
          millisecond: d.getUTCMilliseconds()
        };
      }

      // covert a calendar object to a local timestamp (epoch, but with the offset baked in)
      function objToLocalTS(obj) {
        var d = Date.UTC(obj.year, obj.month - 1, obj.day, obj.hour, obj.minute, obj.second, obj.millisecond);

        // javascript is stupid and i hate it
        if (obj.year < 100 && obj.year >= 0) {
          d = new Date(d);
          d.setUTCFullYear(obj.year);
        }
        return +d;
      }

      // convert a calendar object to a epoch timestamp
      function objToTS(obj, offset, zone) {
        return fixOffset(objToLocalTS(obj), offset, zone);
      }

      // create a new DT instance by adding a duration, adjusting for DSTs
      function adjustTime(inst, dur) {
        var oPre = inst.o,
            c = Object.assign({}, inst.c, {
          year: inst.c.year + dur.years,
          month: inst.c.month + dur.months,
          day: inst.c.day + dur.days + dur.weeks * 7
        }),
            millisToAdd = Duration.fromObject({
          hours: dur.hours,
          minutes: dur.minutes,
          seconds: dur.seconds,
          milliseconds: dur.milliseconds
        }).as('milliseconds'),
            localTS = objToLocalTS(c);

        var _fixOffset = fixOffset(localTS, oPre, inst.zone),
            _fixOffset2 = slicedToArray(_fixOffset, 2),
            ts = _fixOffset2[0],
            o = _fixOffset2[1];

        if (millisToAdd !== 0) {
          ts += millisToAdd;
          // that could have changed the offset by going over a DST, but we want to keep the ts the same
          o = inst.zone.offset(ts);
        }

        return { ts: ts, o: o };
      }

      // helper useful in turning the results of parsing into real dates
      // by handling the zone options
      function parseDataToDateTime(parsed, parsedZone, opts) {
        var setZone = opts.setZone,
            zone = opts.zone;

        if (parsed && Object.keys(parsed).length !== 0) {
          var interpretationZone = parsedZone || zone,
              inst = DateTime.fromObject(Object.assign(parsed, opts, {
            zone: interpretationZone
          }));
          return setZone ? inst : inst.setZone(zone);
        } else {
          return DateTime.invalid(UNPARSABLE);
        }
      }

      // if you want to output a technical format (e.g. RFC 2822), this helper
      // helps handle the details
      function toTechFormat(dt, format) {
        return dt.isValid ? Formatter.create(Locale.create('en-US')).formatDateTimeFromString(dt, format) : null;
      }

      // technical time formats (e.g. the time part of ISO 8601), take some options
      // and this commonizes their handling
      function toTechTimeFormat(dt, _ref) {
        var _ref$suppressSeconds = _ref.suppressSeconds,
            suppressSeconds = _ref$suppressSeconds === undefined ? false : _ref$suppressSeconds,
            _ref$suppressMillisec = _ref.suppressMilliseconds,
            suppressMilliseconds = _ref$suppressMillisec === undefined ? false : _ref$suppressMillisec,
            _ref$includeOffset = _ref.includeOffset,
            includeOffset = _ref$includeOffset === undefined ? true : _ref$includeOffset,
            _ref$includeZone = _ref.includeZone,
            includeZone = _ref$includeZone === undefined ? false : _ref$includeZone,
            _ref$spaceZone = _ref.spaceZone,
            spaceZone = _ref$spaceZone === undefined ? false : _ref$spaceZone;

        var fmt = 'HH:mm';

        if (!suppressSeconds || dt.second !== 0 || dt.millisecond !== 0) {
          fmt += ':ss';
          if (!suppressMilliseconds || dt.millisecond !== 0) {
            fmt += '.SSS';
          }
        }

        if ((includeZone || includeOffset) && spaceZone) {
          fmt += ' ';
        }

        if (includeZone) {
          fmt += 'z';
        } else if (includeOffset) {
          fmt += 'ZZ';
        }

        return toTechFormat(dt, fmt);
      }

      // defaults for unspecified units in the supported calendars
      var defaultUnitValues = {
        month: 1,
        day: 1,
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0
      };
      var defaultWeekUnitValues = {
        weekNumber: 1,
        weekday: 1,
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0
      };
      var defaultOrdinalUnitValues = {
        ordinal: 1,
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0
      };

      // Units in the supported calendars, sorted by bigness
      var orderedUnits = ['year', 'month', 'day', 'hour', 'minute', 'second', 'millisecond'];
      var orderedWeekUnits = ['weekYear', 'weekNumber', 'weekday', 'hour', 'minute', 'second', 'millisecond'];
      var orderedOrdinalUnits = ['year', 'ordinal', 'hour', 'minute', 'second', 'millisecond'];

      // standardize case and plurality in units
      function normalizeUnit(unit) {
        var ignoreUnknown = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : false;

        var normalized = {
          year: 'year',
          years: 'year',
          month: 'month',
          months: 'month',
          day: 'day',
          days: 'day',
          hour: 'hour',
          hours: 'hour',
          minute: 'minute',
          minutes: 'minute',
          second: 'second',
          seconds: 'second',
          millisecond: 'millisecond',
          milliseconds: 'millisecond',
          weekday: 'weekday',
          weekdays: 'weekday',
          weeknumber: 'weekNumber',
          weeksnumber: 'weekNumber',
          weeknumbers: 'weekNumber',
          weekyear: 'weekYear',
          weekyears: 'weekYear',
          ordinal: 'ordinal'
        }[unit ? unit.toLowerCase() : unit];

        if (!ignoreUnknown && !normalized) throw new InvalidUnitError(unit);

        return normalized;
      }

      // this is a dumbed down version of fromObject() that runs about 60% faster
      // but doesn't do any validation, makes a bunch of assumptions about what units
      // are present, and so on.
      function quickDT(obj, zone) {
        // assume we have the higher-order units
        var _iteratorNormalCompletion = true;
        var _didIteratorError = false;
        var _iteratorError = undefined;

        try {
          for (var _iterator = orderedUnits[Symbol.iterator](), _step; !(_iteratorNormalCompletion = (_step = _iterator.next()).done); _iteratorNormalCompletion = true) {
            var u = _step.value;

            if (Util.isUndefined(obj[u])) {
              obj[u] = defaultUnitValues[u];
            }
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

        var invalidReason = Conversions.hasInvalidGregorianData(obj) || Conversions.hasInvalidTimeData(obj);
        if (invalidReason) {
          return DateTime.invalid(invalidReason);
        }

        var tsNow = Settings.now(),
            offsetProvis = zone.offset(tsNow),
            _objToTS = objToTS(obj, offsetProvis, zone),
            _objToTS2 = slicedToArray(_objToTS, 2),
            ts = _objToTS2[0],
            o = _objToTS2[1];

        return new DateTime({
          ts: ts,
          zone: zone,
          o: o
        });
      }

      /**
       * A DateTime is an immutable data structure representing a specific date and time and accompanying methods. It contains class and instance methods for creating, parsing, interrogating, transforming, and formatting them.
       *
       * A DateTime comprises of:
       * * A timestamp. Each DateTime instance refers to a specific millisecond of the Unix epoch.
       * * A time zone. Each instance is considered in the context of a specific zone (by default the local system's zone).
       * * Configuration properties that effect how output strings are formatted, such as `locale`, `numberingSystem`, and `outputCalendar`.
       *
       * Here is a brief overview of the most commonly used functionality it provides:
       *
       * * **Creation**: To create a DateTime from its components, use one of its factory class methods: {@link local}, {@link utc}, and (most flexibly) {@link fromObject}. To create one from a standard string format, use {@link fromISO}, {@link fromHTTP}, and {@link fromRFC2822}. To create one from a custom string format, use {@link fromString}. To create one from a native JS date, use {@link fromJSDate}.
       * * **Gregorian calendar and time**: To examine the Gregorian properties of a DateTime individually (i.e as opposed to collectively through {@link toObject}), use the {@link year}, {@link month},
       * {@link day}, {@link hour}, {@link minute}, {@link second}, {@link millisecond} accessors.
       * * **Week calendar**: For ISO week calendar attributes, see the {@link weekYear}, {@link weekNumber}, and {@link weekday} accessors.
       * * **Configuration** See the {@link locale} and {@link numberingSystem} accessors.
       * * **Transformation**: To transform the DateTime into other DateTimes, use {@link set}, {@link reconfigure}, {@link setZone}, {@link setLocale}, {@link plus}, {@link minus}, {@link endOf}, {@link startOf}, {@link toUTC}, and {@link toLocal}.
       * * **Output**: To convert the DateTime to other representations, use the {@link toJSON}, {@link toISO}, {@link toHTTP}, {@link toObject}, {@link toRFC2822}, {@link toString}, {@link toLocaleString}, {@link toFormat}, {@link valueOf} and {@link toJSDate}.
       *
       * There's plenty others documented below. In addition, for more information on subtler topics like internationalization, time zones, alternative calendars, validity, and so on, see the external documentation.
       */
      var DateTime = function () {
        /**
         * @access private
         */
        function DateTime(config) {
          classCallCheck(this, DateTime);

          var zone = config.zone || Settings.defaultZone,
              invalidReason = config.invalidReason || (Number.isNaN(config.ts) ? INVALID_INPUT : null) || (!zone.isValid ? UNSUPPORTED_ZONE : null);
          /**
           * @access private
           */
          this.ts = Util.isUndefined(config.ts) ? Settings.now() : config.ts;

          var c = null,
              o = null;
          if (!invalidReason) {
            var unchanged = config.old && config.old.ts === this.ts && config.old.zone.equals(zone);
            c = unchanged ? config.old.c : tsToObj(this.ts, zone.offset(this.ts));
            o = unchanged ? config.old.o : zone.offset(this.ts);
          }

          /**
           * @access private
           */
          this.zone = zone;
          /**
           * @access private
           */
          this.loc = config.loc || Locale.create();
          /**
           * @access private
           */
          this.invalid = invalidReason;
          /**
           * @access private
           */
          this.weekData = null;
          /**
           * @access private
           */
          this.c = c;
          /**
           * @access private
           */
          this.o = o;
        }

        // CONSTRUCT

        /**
         * Create a local DateTime
         * @param {number} year - The calendar year. If omitted (as in, call `local()` with no arguments), the current time will be used
         * @param {number} [month=1] - The month, 1-indexed
         * @param {number} [day=1] - The day of the month
         * @param {number} [hour=0] - The hour of the day, in 24-hour time
         * @param {number} [minute=0] - The minute of the hour, i.e. a number between 0 and 59
         * @param {number} [second=0] - The second of the minute, i.e. a number between 0 and 59
         * @param {number} [millisecond=0] - The millisecond of the second, i.e. a number between 0 and 999
         * @example DateTime.local()                            //~> now
         * @example DateTime.local(2017)                        //~> 2017-01-01T00:00:00
         * @example DateTime.local(2017, 3)                     //~> 2017-03-01T00:00:00
         * @example DateTime.local(2017, 3, 12)                 //~> 2017-03-12T00:00:00
         * @example DateTime.local(2017, 3, 12, 5)              //~> 2017-03-12T05:00:00
         * @example DateTime.local(2017, 3, 12, 5, 45)          //~> 2017-03-12T05:45:00
         * @example DateTime.local(2017, 3, 12, 5, 45, 10)      //~> 2017-03-12T05:45:10
         * @example DateTime.local(2017, 3, 12, 5, 45, 10, 765) //~> 2017-03-12T05:45:10.675
         * @return {DateTime}
         */

        createClass(DateTime, [{
          key: 'get',

          // INFO

          /**
           * Get the value of unit.
           * @param {string} unit - a unit such as 'minute' or 'day'
           * @example DateTime.local(2017, 7, 4).get('month'); //=> 7
           * @example DateTime.local(2017, 7, 4).get('day'); //=> 4
           * @return {number}
           */
          value: function get$$1(unit) {
            return this[unit];
          }

          /**
           * Returns whether the DateTime is valid. Invalid DateTimes occur when:
           * * The DateTime was created from invalid calendar information, such as the 13th month or February 30
           * * The DateTime was created by an operation on another invalid date
           * @return {boolean}
           */

        }, {
          key: 'resolvedLocaleOpts',

          /**
           * Returns the resolved Intl options for this DateTime.
           * This is useful in understanding the behavior of formatting methods
           * @param {object} opts - the same options as toLocaleString
           * @return {object}
           */
          value: function resolvedLocaleOpts() {
            var opts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {};

            var _Formatter$create$res = Formatter.create(this.loc.clone(opts), opts).resolvedOptions(this),
                locale = _Formatter$create$res.locale,
                numberingSystem = _Formatter$create$res.numberingSystem,
                calendar = _Formatter$create$res.calendar;

            return { locale: locale, numberingSystem: numberingSystem, outputCalendar: calendar };
          }

          // TRANSFORM

          /**
           * "Set" the DateTime's zone to UTC. Returns a newly-constructed DateTime.
           *
           * Equivalent to {@link setZone}('utc')
           * @param {number} [offset=0] - optionally, an offset from UTC in minutes
           * @param {object} [opts={}] - options to pass to `setZone()`
           * @return {DateTime}
           */

        }, {
          key: 'toUTC',
          value: function toUTC() {
            var offset = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 0;
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            return this.setZone(FixedOffsetZone.instance(offset), opts);
          }

          /**
           * "Set" the DateTime's zone to the host's local zone. Returns a newly-constructed DateTime.
           *
           * Equivalent to `setZone('local')`
           * @return {DateTime}
           */

        }, {
          key: 'toLocal',
          value: function toLocal() {
            return this.setZone(new LocalZone());
          }

          /**
           * "Set" the DateTime's zone to specified zone. Returns a newly-constructed DateTime.
           *
           * By default, the setter keeps the underlying time the same (as in, the same UTC timestamp), but the new instance will report different local times and consider DSTs when making computations, as with {@link plus}. You may wish to use {@link toLocal} and {@link toUTC} which provide simple convenience wrappers for commonly used zones.
           * @param {string|Zone} [zone='local'] - a zone identifier. As a string, that can be any IANA zone supported by the host environment, or a fixed-offset name of the form 'utc+3', or the strings 'local' or 'utc'. You may also supply an instance of a {@link Zone} class.
           * @param {object} opts - options
           * @param {boolean} [opts.keepCalendarTime=false] - If true, adjust the underlying time so that the local time stays the same, but in the target zone. You should rarely need this.
           * @return {DateTime}
           */

        }, {
          key: 'setZone',
          value: function setZone(zone) {
            var _ref2 = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {},
                _ref2$keepCalendarTim = _ref2.keepCalendarTime,
                keepCalendarTime = _ref2$keepCalendarTim === undefined ? false : _ref2$keepCalendarTim;

            zone = Util.normalizeZone(zone);
            if (zone.equals(this.zone)) {
              return this;
            } else if (!zone.isValid) {
              return DateTime.invalid(UNSUPPORTED_ZONE);
            } else {
              var newTS = keepCalendarTime ? this.ts + (this.o - zone.offset(this.ts)) * 60 * 1000 : this.ts;
              return clone(this, { ts: newTS, zone: zone });
            }
          }

          /**
           * "Set" the locale, numberingSystem, or outputCalendar. Returns a newly-constructed DateTime.
           * @param {object} properties - the properties to set
           * @example DateTime.local(2017, 5, 25).reconfigure({ locale: 'en-GB' })
           * @return {DateTime}
           */

        }, {
          key: 'reconfigure',
          value: function reconfigure() {
            var _ref3 = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {},
                locale = _ref3.locale,
                numberingSystem = _ref3.numberingSystem,
                outputCalendar = _ref3.outputCalendar;

            var loc = this.loc.clone({ locale: locale, numberingSystem: numberingSystem, outputCalendar: outputCalendar });
            return clone(this, { loc: loc });
          }

          /**
           * "Set" the locale. Returns a newly-constructed DateTime.
           * Just a convenient alias for reconfigure({ locale })
           * @example DateTime.local(2017, 5, 25).setLocale('en-GB')
           * @return {DateTime}
           */

        }, {
          key: 'setLocale',
          value: function setLocale(locale) {
            return this.reconfigure({ locale: locale });
          }

          /**
           * "Set" the values of specified units. Returns a newly-constructed DateTime.
           * You can only set units with this method; for "setting" metadata, see {@link reconfigure} and {@link setZone}.
           * @param {object} values - a mapping of units to numbers
           * @example dt.set({ year: 2017 })
           * @example dt.set({ hour: 8, minute: 30 })
           * @example dt.set({ weekday: 5 })
           * @example dt.set({ year: 2005, ordinal: 234 })
           * @return {DateTime}
           */

        }, {
          key: 'set',
          value: function set$$1(values) {
            if (!this.isValid) return this;

            var normalized = Util.normalizeObject(values, normalizeUnit),
                settingWeekStuff = !Util.isUndefined(normalized.weekYear) || !Util.isUndefined(normalized.weekNumber) || !Util.isUndefined(normalized.weekday);

            var mixed = void 0;
            if (settingWeekStuff) {
              mixed = Conversions.weekToGregorian(Object.assign(Conversions.gregorianToWeek(this.c), normalized));
            } else if (!Util.isUndefined(normalized.ordinal)) {
              mixed = Conversions.ordinalToGregorian(Object.assign(Conversions.gregorianToOrdinal(this.c), normalized));
            } else {
              mixed = Object.assign(this.toObject(), normalized);

              // if we didn't set the day but we ended up on an overflow date,
              // use the last day of the right month
              if (Util.isUndefined(normalized.day)) {
                mixed.day = Math.min(Util.daysInMonth(mixed.year, mixed.month), mixed.day);
              }
            }

            var _objToTS3 = objToTS(mixed, this.o, this.zone),
                _objToTS4 = slicedToArray(_objToTS3, 2),
                ts = _objToTS4[0],
                o = _objToTS4[1];

            return clone(this, { ts: ts, o: o });
          }

          /**
           * Add a period of time to this DateTime and return the resulting DateTime
           *
           * Adding hours, minutes, seconds, or milliseconds increases the timestamp by the right number of milliseconds. Adding days, months, or years shifts the calendar, accounting for DSTs and leap years along the way. Thus, `dt.plus({ hours: 24 })` may result in a different time than `dt.plus({ days: 1 })` if there's a DST shift in between.
           * @param {Duration|number|object} duration - The amount to add. Either a Luxon Duration, a number of milliseconds, the object argument to Duration.fromObject()
           * @example DateTime.local().plus(123) //~> in 123 milliseconds
           * @example DateTime.local().plus({ minutes: 15 }) //~> in 15 minutes
           * @example DateTime.local().plus({ days: 1 }) //~> this time tomorrow
           * @example DateTime.local().plus({ days: -1 }) //~> this time yesterday
           * @example DateTime.local().plus({ hours: 3, minutes: 13 }) //~> in 1 hr, 13 min
           * @example DateTime.local().plus(Duration.fromObject({ hours: 3, minutes: 13 })) //~> in 1 hr, 13 min
           * @return {DateTime}
           */

        }, {
          key: 'plus',
          value: function plus(duration) {
            if (!this.isValid) return this;
            var dur = Util.friendlyDuration(duration);
            return clone(this, adjustTime(this, dur));
          }

          /**
           * Subtract a period of time to this DateTime and return the resulting DateTime
           * See {@link plus}
           * @param {Duration|number|object} duration - The amount to subtract. Either a Luxon Duration, a number of milliseconds, the object argument to Duration.fromObject()
           @return {DateTime}
          */

        }, {
          key: 'minus',
          value: function minus(duration) {
            if (!this.isValid) return this;
            var dur = Util.friendlyDuration(duration).negate();
            return clone(this, adjustTime(this, dur));
          }

          /**
           * "Set" this DateTime to the beginning of a unit of time.
           * @param {string} unit - The unit to go to the beginning of. Can be 'year', 'month', 'day', 'hour', 'minute', 'second', or 'millisecond'.
           * @example DateTime.local(2014, 3, 3).startOf('month').toISODate(); //=> '2014-03-01'
           * @example DateTime.local(2014, 3, 3).startOf('year').toISODate(); //=> '2014-01-01'
           * @example DateTime.local(2014, 3, 3, 5, 30).startOf('day').toISOTime(); //=> '00:00.000-05:00'
           * @example DateTime.local(2014, 3, 3, 5, 30).startOf('hour').toISOTime(); //=> '05:00:00.000-05:00'
           * @return {DateTime}
           */

        }, {
          key: 'startOf',
          value: function startOf(unit) {
            if (!this.isValid) return this;
            var o = {},
                normalizedUnit = Duration.normalizeUnit(unit);
            switch (normalizedUnit) {
              case 'years':
                o.month = 1;
              // falls through
              case 'months':
                o.day = 1;
              // falls through
              case 'weeks':
              case 'days':
                o.hour = 0;
              // falls through
              case 'hours':
                o.minute = 0;
              // falls through
              case 'minutes':
                o.second = 0;
              // falls through
              case 'seconds':
                o.millisecond = 0;
                break;
              case 'milliseconds':
                break;
              default:
                throw new InvalidUnitError(unit);
            }

            if (normalizedUnit === 'weeks') {
              o.weekday = 1;
            }

            return this.set(o);
          }

          /**
           * "Set" this DateTime to the end (i.e. the last millisecond) of a unit of time
           * @param {string} unit - The unit to go to the end of. Can be 'year', 'month', 'day', 'hour', 'minute', 'second', or 'millisecond'.
           * @example DateTime.local(2014, 3, 3).endOf('month').toISO(); //=> '2014-03-03T00:00:00.000-05:00'
           * @example DateTime.local(2014, 3, 3).endOf('year').toISO(); //=> '2014-12-31T23:59:59.999-05:00'
           * @example DateTime.local(2014, 3, 3, 5, 30).endOf('day').toISO(); //=> '2014-03-03T23:59:59.999-05:00'
           * @example DateTime.local(2014, 3, 3, 5, 30).endOf('hour').toISO(); //=> '2014-03-03T05:59:59.999-05:00'
           * @return {DateTime}
           */

        }, {
          key: 'endOf',
          value: function endOf(unit) {
            return this.isValid ? this.startOf(unit).plus(defineProperty({}, unit, 1)).minus(1) : this;
          }

          // OUTPUT

          /**
           * Returns a string representation of this DateTime formatted according to the specified format string.
           * **You may not want this.** See {@link toLocaleString} for a more flexible formatting tool. See the documentation for the specific format tokens supported.
           * Defaults to en-US if no locale has been specified, regardless of the system's locale
           * @param {string} fmt - the format string
           * @param {object} opts - options
           * @param {boolean} opts.round - round numerical values
           * @example DateTime.local().toFormat('yyyy LLL dd') //=> '2017 avr. 22'
           * @example DateTime.local().setLocale('fr').toFormat('yyyy LLL dd') //=> '2017 Apr 22'
           * @example DateTime.local().toFormat("HH 'hours and' mm 'minutes'") //=> '20 hours and 55 minutes'
           * @return {string}
           */

        }, {
          key: 'toFormat',
          value: function toFormat(fmt) {
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            return this.isValid ? Formatter.create(this.loc.redefaultToEN(), opts).formatDateTimeFromString(this, fmt) : INVALID;
          }

          /**
           * Returns a localized string representing this date. Accepts the same options as the Intl.DateTimeFormat constructor and any presets defined by Luxon, such as `DateTime.DATE_FULL` or `DateTime.TIME_SIMPLE`.
           * The exact behavior of this method is browser-specific, but in general it will return an appropriate representation.
           * of the DateTime in the assigned locale.
           * Defaults to the system's locale if no locale has been specified
           * @see https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/DateTimeFormat
           * @param opts {object} - Intl.DateTimeFormat constructor options
           * @example DateTime.local().toLocaleString(); //=> 4/20/2017
           * @example DateTime.local().setLocale('en-gb').toLocaleString(); //=> '20/04/2017'
           * @example DateTime.local().toLocaleString(DateTime.DATE_FULL); //=> 'April 20, 2017'
           * @example DateTime.local().toLocaleString(DateTime.TIME_SIMPLE); //=> '11:32 AM'
           * @example DateTime.local().toLocaleString(DateTime.DATETIME_SHORT); //=> '4/20/2017, 11:32 AM'
           * @example DateTime.local().toLocaleString({weekday: 'long', month: 'long', day: '2-digit'}); //=> 'Thu, Apr 20'
           * @example DateTime.local().toLocaleString({weekday: 'long', month: 'long', day: '2-digit', hour: '2-digit', minute: '2-digit'}); //=> 'Thu, Apr 20, 11:27'
           * @example DateTime.local().toLocaleString({hour: '2-digit', minute: '2-digit'}); //=> '11:32'
           * @return {string}
           */

        }, {
          key: 'toLocaleString',
          value: function toLocaleString() {
            var opts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : Formats.DATE_SHORT;

            return this.isValid ? Formatter.create(this.loc.clone(opts), opts).formatDateTime(this) : INVALID;
          }

          /**
           * Returns an array of format "parts", i.e. individual tokens along with metadata. This is allows callers to post-process individual sections of the formatted output.
           * Defaults to the system's locale if no locale has been specified
           * @see https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/DateTimeFormat/formatToParts
           * @param opts {object} - Intl.DateTimeFormat constructor options, same as `toLocaleString`.
           * @example DateTime.local().toLocaleString(); //=> [
           *                                    //=>   { type: 'day', value: '25' },
           *                                    //=>   { type: 'literal', value: '/' },
           *                                    //=>   { type: 'month', value: '05' },
           *                                    //=>   { type: 'literal', value: '/' },
           *                                    //=>   { type: 'year', value: '1982' }
           *                                    //=> ]
           */

        }, {
          key: 'toLocaleParts',
          value: function toLocaleParts() {
            var opts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {};

            return this.isValid ? Formatter.create(this.loc.clone(opts), opts).formatDateTimeParts(this) : [];
          }

          /**
           * Returns an ISO 8601-compliant string representation of this DateTime
           * @param {object} opts - options
           * @param {boolean} [opts.suppressMilliseconds=false] - exclude milliseconds from the format if they're 0
           * @param {boolean} [opts.suppressSeconds=false] - exclude seconds from the format if they're 0
           * @param {boolean} [opts.includeOffset=true] - include the offset, such as 'Z' or '-04:00'
           * @example DateTime.utc(1982, 5, 25).toISO() //=> '1982-05-25T00:00:00.000Z'
           * @example DateTime.local().toISO() //=> '2017-04-22T20:47:05.335-04:00'
           * @example DateTime.local().toISO({ includeOffset: false }) //=> '2017-04-22T20:47:05.335'
           * @return {string}
           */

        }, {
          key: 'toISO',
          value: function toISO() {
            var opts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {};

            if (!this.isValid) {
              return null;
            }

            return this.toISODate() + 'T' + this.toISOTime(opts);
          }

          /**
           * Returns an ISO 8601-compliant string representation of this DateTime's date component
           * @example DateTime.utc(1982, 5, 25).toISODate() //=> '1982-05-25'
           * @return {string}
           */

        }, {
          key: 'toISODate',
          value: function toISODate() {
            return toTechFormat(this, 'yyyy-MM-dd');
          }

          /**
           * Returns an ISO 8601-compliant string representation of this DateTime's week date
           * @example DateTime.utc(1982, 5, 25).toISOWeekDate() //=> '1982-W21-2'
           * @return {string}
           */

        }, {
          key: 'toISOWeekDate',
          value: function toISOWeekDate() {
            return toTechFormat(this, "kkkk-'W'WW-c");
          }

          /**
           * Returns an ISO 8601-compliant string representation of this DateTime's time component
           * @param {object} opts - options
           * @param {boolean} [opts.suppressMilliseconds=false] - exclude milliseconds from the format if they're 0
           * @param {boolean} [opts.suppressSeconds=false] - exclude seconds from the format if they're 0
           * @param {boolean} [opts.includeOffset=true] - include the offset, such as 'Z' or '-04:00'
           * @example DateTime.utc().hour(7).minute(34).toISOTime() //=> '07:34:19.361Z'
           * @example DateTime.utc().hour(7).minute(34).toISOTime({ suppressSeconds: true }) //=> '07:34Z'
           * @return {string}
           */

        }, {
          key: 'toISOTime',
          value: function toISOTime() {
            var _ref4 = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {},
                _ref4$suppressMillise = _ref4.suppressMilliseconds,
                suppressMilliseconds = _ref4$suppressMillise === undefined ? false : _ref4$suppressMillise,
                _ref4$suppressSeconds = _ref4.suppressSeconds,
                suppressSeconds = _ref4$suppressSeconds === undefined ? false : _ref4$suppressSeconds,
                _ref4$includeOffset = _ref4.includeOffset,
                includeOffset = _ref4$includeOffset === undefined ? true : _ref4$includeOffset;

            return toTechTimeFormat(this, { suppressSeconds: suppressSeconds, suppressMilliseconds: suppressMilliseconds, includeOffset: includeOffset });
          }

          /**
           * Returns an RFC 2822-compatible string representation of this DateTime, always in UTC
           * @example DateTime.utc(2014, 7, 13).toRFC2822() //=> 'Sun, 13 Jul 2014 00:00:00 +0000'
           * @example DateTime.local(2014, 7, 13).toRFC2822() //=> 'Sun, 13 Jul 2014 00:00:00 -0400'
           * @return {string}
           */

        }, {
          key: 'toRFC2822',
          value: function toRFC2822() {
            return toTechFormat(this, 'EEE, dd LLL yyyy hh:mm:ss ZZZ');
          }

          /**
           * Returns a string representation of this DateTime appropriate for use in HTTP headers.
           * Specifically, the string conforms to RFC 1123.
           * @see https://www.w3.org/Protocols/rfc2616/rfc2616-sec3.html#sec3.3.1
           * @example DateTime.utc(2014, 7, 13).toHTTP() //=> 'Sun, 13 Jul 2014 00:00:00 GMT'
           * @example DateTime.utc(2014, 7, 13, 19).toHTTP() //=> 'Sun, 13 Jul 2014 19:00:00 GMT'
           * @return {string}
           */

        }, {
          key: 'toHTTP',
          value: function toHTTP() {
            return toTechFormat(this.toUTC(), "EEE, dd LLL yyyy HH:mm:ss 'GMT'");
          }

          /**
           * Returns a string representation of this DateTime appropriate for use in SQL Date
           * @example DateTime.utc(2014, 7, 13).toSQLDate() //=> '2014-07-13'
           * @return {string}
           */

        }, {
          key: 'toSQLDate',
          value: function toSQLDate() {
            return toTechFormat(this, 'yyyy-MM-dd');
          }

          /**
           * Returns a string representation of this DateTime appropriate for use in SQL Time
           * @param {object} opts - options
           * @param {boolean} [opts.includeZone=false] - include the zone, such as 'America/New_York'. Overides includeOffset.
           * @param {boolean} [opts.includeOffset=true] - include the offset, such as 'Z' or '-04:00'
           * @example DateTime.utc().toSQL() //=> '05:15:16.345'
           * @example DateTime.local().toSQL() //=> '05:15:16.345 -04:00'
           * @example DateTime.local().toSQL({ includeOffset: false }) //=> '05:15:16.345'
           * @example DateTime.local().toSQL({ includeZone: false }) //=> '05:15:16.345 America/New_York'
           * @return {string}
           */

        }, {
          key: 'toSQLTime',
          value: function toSQLTime() {
            var _ref5 = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {},
                _ref5$includeOffset = _ref5.includeOffset,
                includeOffset = _ref5$includeOffset === undefined ? true : _ref5$includeOffset,
                _ref5$includeZone = _ref5.includeZone,
                includeZone = _ref5$includeZone === undefined ? false : _ref5$includeZone;

            return toTechTimeFormat(this, { includeOffset: includeOffset, includeZone: includeZone, spaceZone: true });
          }

          /**
           * Returns a string representation of this DateTime appropriate for use in SQL DateTime
           * @param {object} opts - options
           * @param {boolean} [opts.includeZone=false] - include the zone, such as 'America/New_York'. Overrides includeOffset.
           * @param {boolean} [opts.includeOffset=true] - include the offset, such as 'Z' or '-04:00'
           * @example DateTime.utc(2014, 7, 13).toSQL() //=> '2014-07-13 00:00:00.000 Z'
           * @example DateTime.local(2014, 7, 13).toSQL() //=> '2014-07-13 00:00:00.000 -04:00'
           * @example DateTime.local(2014, 7, 13).toSQL({ includeOffset: false }) //=> '2014-07-13 00:00:00.000'
           * @example DateTime.local(2014, 7, 13).toSQL({ includeZone: false }) //=> '2014-07-13 00:00:00.000 America/New_York'
           * @return {string}
           */

        }, {
          key: 'toSQL',
          value: function toSQL() {
            var opts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {};

            if (!this.isValid) {
              return null;
            }

            return this.toSQLDate() + ' ' + this.toSQLTime(opts);
          }

          /**
           * Returns a string representation of this DateTime appropriate for debugging
           * @return {string}
           */

        }, {
          key: 'toString',
          value: function toString() {
            return this.isValid ? this.toISO() : INVALID;
          }

          /**
           * Returns a string representation of this DateTime appropriate for the REPL.
           * @return {string}
           */

        }, {
          key: 'inspect',
          value: function inspect() {
            if (this.isValid) {
              return 'DateTime {\n  ts: ' + this.toISO() + ',\n  zone: ' + this.zone.name + ',\n  locale: ' + this.locale + ' }';
            } else {
              return 'DateTime { Invalid, reason: ' + this.invalidReason + ' }';
            }
          }

          /**
           * Returns the epoch milliseconds of this DateTime
           * @return {number}
           */

        }, {
          key: 'valueOf',
          value: function valueOf() {
            return this.isValid ? this.ts : NaN;
          }

          /**
           * Returns an ISO 8601 representation of this DateTime appropriate for use in JSON.
           * @return {string}
           */

        }, {
          key: 'toJSON',
          value: function toJSON() {
            return this.toISO();
          }

          /**
           * Returns a Javascript object with this DateTime's year, month, day, and so on.
           * @param opts - options for generating the object
           * @param {boolean} [opts.includeConfig=false] - include configuration attributes in the output
           * @example DateTime.local().toObject() //=> { year: 2017, month: 4, day: 22, hour: 20, minute: 49, second: 42, millisecond: 268 }
           * @return {object}
           */

        }, {
          key: 'toObject',
          value: function toObject() {
            var opts = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : {};

            if (!this.isValid) return {};

            var base = Object.assign({}, this.c);

            if (opts.includeConfig) {
              base.outputCalendar = this.outputCalendar;
              base.numberingSystem = this.loc.numberingSystem;
              base.locale = this.loc.locale;
            }
            return base;
          }

          /**
           * Returns a Javascript Date equivalent to this DateTime.
           * @return {Date}
           */

        }, {
          key: 'toJSDate',
          value: function toJSDate() {
            return new Date(this.isValid ? this.ts : NaN);
          }

          // COMPARE

          /**
           * Return the difference between two DateTimes as a Duration.
           * @param {DateTime} otherDateTime - the DateTime to compare this one to
           * @param {string|string[]} [unit=['milliseconds']] - the unit or array of units (such as 'hours' or 'days') to include in the duration.
           * @param {Object} opts - options that affect the creation of the Duration
           * @param {string} [opts.conversionAccuracy='casual'] - the conversion system to use
           * @example
           * var i1 = DateTime.fromISO('1982-05-25T09:45'),
           *     i2 = DateTime.fromISO('1983-10-14T10:30');
           * i2.diff(i1).toObject() //=> { milliseconds: 43807500000 }
           * i2.diff(i1, 'hours').toObject() //=> { hours: 12168.75 }
           * i2.diff(i1, ['months', 'days']).toObject() //=> { months: 16, days: 19.03125 }
           * i2.diff(i1, ['months', 'days', 'hours']).toObject() //=> { months: 16, days: 19, hours: 0.75 }
           * @return {Duration}
           */

        }, {
          key: 'diff',
          value: function diff(otherDateTime) {
            var unit = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 'milliseconds';
            var opts = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : {};

            if (!this.isValid || !otherDateTime.isValid) return Duration.invalid(this.invalidReason || otherDateTime.invalidReason);

            var units = Util.maybeArray(unit).map(Duration.normalizeUnit);

            var flipped = otherDateTime.valueOf() > this.valueOf(),
                post = flipped ? otherDateTime : this,
                accum = {};

            var cursor = flipped ? this : otherDateTime,
                lowestOrder = null;

            if (units.indexOf('years') >= 0) {
              var dYear = post.year - cursor.year;

              cursor = cursor.set({ year: post.year });

              if (cursor > post) {
                cursor = cursor.minus({ years: 1 });
                dYear -= 1;
              }

              accum.years = dYear;
              lowestOrder = 'years';
            }

            if (units.indexOf('months') >= 0) {
              var _dYear = post.year - cursor.year;
              var dMonth = post.month - cursor.month + _dYear * 12;

              cursor = cursor.set({ year: post.year, month: post.month });

              if (cursor > post) {
                cursor = cursor.minus({ months: 1 });
                dMonth -= 1;
              }

              accum.months = dMonth;
              lowestOrder = 'months';
            }

            var computeDayDelta = function computeDayDelta() {
              var utcDayStart = function utcDayStart(dt) {
                return dt.toUTC(0, { keepCalendarTime: true }).startOf('day').valueOf();
              },
                  ms = utcDayStart(post) - utcDayStart(cursor);
              return Math.floor(Duration.fromMillis(ms, opts).shiftTo('days').days);
            };

            if (units.indexOf('weeks') >= 0) {
              var days = computeDayDelta();
              var weeks = (days - days % 7) / 7;
              cursor = cursor.plus({ weeks: weeks });

              if (cursor > post) {
                cursor = cursor.minus({ weeks: 1 });
                weeks -= 1;
              }

              accum.weeks = weeks;
              lowestOrder = 'weeks';
            }

            if (units.indexOf('days') >= 0) {
              var _days = computeDayDelta();
              cursor = cursor.set({
                year: post.year,
                month: post.month,
                day: post.day
              });

              if (cursor > post) {
                cursor = cursor.minus({ days: 1 });
                _days -= 1;
              }

              accum.days = _days;
              lowestOrder = 'days';
            }

            var remaining = Duration.fromMillis(post - cursor, opts),
                moreUnits = units.filter(function (u) {
              return ['hours', 'minutes', 'seconds', 'milliseconds'].indexOf(u) >= 0;
            }),
                shiftTo = moreUnits.length > 0 ? moreUnits : [lowestOrder],
                shifted = remaining.shiftTo.apply(remaining, toConsumableArray(shiftTo)),
                merged = shifted.plus(Duration.fromObject(Object.assign(accum, opts)));

            return flipped ? merged.negate() : merged;
          }

          /**
           * Return the difference between this DateTime and right now.
           * See {@link diff}
           * @param {string|string[]} [unit=['milliseconds']] - the unit or units units (such as 'hours' or 'days') to include in the duration
           * @param {Object} opts - options that affect the creation of the Duration
           * @param {string} [opts.conversionAccuracy='casual'] - the conversion system to use
           * @return {Duration}
           */

        }, {
          key: 'diffNow',
          value: function diffNow() {
            var unit = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 'milliseconds';
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            return this.diff(DateTime.local(), unit, opts);
          }

          /**
           * Return an Interval spanning between this DateTime and another DateTime
           * @param {DateTime} otherDateTime - the other end point of the Interval
           * @return {Duration}
           */

        }, {
          key: 'until',
          value: function until(otherDateTime) {
            return this.isValid ? Interval.fromDateTimes(this, otherDateTime) : this;
          }

          /**
           * Return whether this DateTime is in the same unit of time as another DateTime
           * @param {DateTime} otherDateTime - the other DateTime
           * @param {string} unit - the unit of time to check sameness on
           * @example DateTime.local().hasSame(otherDT, 'day'); //~> true if both the same calendar day
           * @return {boolean}
           */

        }, {
          key: 'hasSame',
          value: function hasSame(otherDateTime, unit) {
            if (!this.isValid) return false;
            if (unit === 'millisecond') {
              return this.valueOf() === otherDateTime.valueOf();
            } else {
              var inputMs = otherDateTime.valueOf();
              return this.startOf(unit) <= inputMs && inputMs <= this.endOf(unit);
            }
          }

          /**
           * Equality check
           * Two DateTimes are equal iff they represent the same millisecond
           * @param {DateTime} other - the other DateTime
           * @return {boolean}
           */

        }, {
          key: 'equals',
          value: function equals(other) {
            return this.isValid && other.isValid ? this.valueOf() === other.valueOf() && this.zone.equals(other.zone) && this.loc.equals(other.loc) : false;
          }

          /**
           * Return the min of several date times
           * @param {...DateTime} dateTimes - the DateTimes from which to choose the minimum
           * @return {DateTime}
           */

        }, {
          key: 'isValid',
          get: function get$$1() {
            return this.invalidReason === null;
          }

          /**
           * Returns an explanation of why this DateTime became invalid, or null if the DateTime is valid
           * @return {string}
           */

        }, {
          key: 'invalidReason',
          get: function get$$1() {
            return this.invalid;
          }

          /**
           * Get the locale of a DateTime, such 'en-GB'. The locale is used when formatting the DateTime
           *
           * @return {string}
           */

        }, {
          key: 'locale',
          get: function get$$1() {
            return this.loc.locale;
          }

          /**
           * Get the numbering system of a DateTime, such 'beng'. The numbering system is used when formatting the DateTime
           *
           * @return {string}
           */

        }, {
          key: 'numberingSystem',
          get: function get$$1() {
            return this.loc.numberingSystem;
          }

          /**
           * Get the output calendar of a DateTime, such 'islamic'. The output calendar is used when formatting the DateTime
           *
           * @return {string}
           */

        }, {
          key: 'outputCalendar',
          get: function get$$1() {
            return this.loc.outputCalendar;
          }

          /**
           * Get the name of the time zone.
           * @return {String}
           */

        }, {
          key: 'zoneName',
          get: function get$$1() {
            return this.zone.name;
          }

          /**
           * Get the year
           * @example DateTime.local(2017, 5, 25).year //=> 2017
           * @return {number}
           */

        }, {
          key: 'year',
          get: function get$$1() {
            return this.isValid ? this.c.year : NaN;
          }

          /**
           * Get the month (1-12).
           * @example DateTime.local(2017, 5, 25).month //=> 5
           * @return {number}
           */

        }, {
          key: 'month',
          get: function get$$1() {
            return this.isValid ? this.c.month : NaN;
          }

          /**
           * Get the day of the month (1-30ish).
           * @example DateTime.local(2017, 5, 25).day //=> 25
           * @return {number}
           */

        }, {
          key: 'day',
          get: function get$$1() {
            return this.isValid ? this.c.day : NaN;
          }

          /**
           * Get the hour of the day (0-23).
           * @example DateTime.local(2017, 5, 25, 9).hour //=> 9
           * @return {number}
           */

        }, {
          key: 'hour',
          get: function get$$1() {
            return this.isValid ? this.c.hour : NaN;
          }

          /**
           * Get the minute of the hour (0-59).
           * @example DateTime.local(2017, 5, 25, 9, 30).minute //=> 30
           * @return {number}
           */

        }, {
          key: 'minute',
          get: function get$$1() {
            return this.isValid ? this.c.minute : NaN;
          }

          /**
           * Get the second of the minute (0-59).
           * @example DateTime.local(2017, 5, 25, 9, 30, 52).second //=> 52
           * @return {number}
           */

        }, {
          key: 'second',
          get: function get$$1() {
            return this.isValid ? this.c.second : NaN;
          }

          /**
           * Get the millisecond of the second (0-999).
           * @example DateTime.local(2017, 5, 25, 9, 30, 52, 654).millisecond //=> 654
           * @return {number}
           */

        }, {
          key: 'millisecond',
          get: function get$$1() {
            return this.isValid ? this.c.millisecond : NaN;
          }

          /**
           * Get the week year
           * @see https://en.wikipedia.org/wiki/ISO_week_date
           * @example DateTime.local(2014, 11, 31).weekYear //=> 2015
           * @return {number}
           */

        }, {
          key: 'weekYear',
          get: function get$$1() {
            return this.isValid ? possiblyCachedWeekData(this).weekYear : NaN;
          }

          /**
           * Get the week number of the week year (1-52ish).
           * @see https://en.wikipedia.org/wiki/ISO_week_date
           * @example DateTime.local(2017, 5, 25).weekNumber //=> 21
           * @return {number}
           */

        }, {
          key: 'weekNumber',
          get: function get$$1() {
            return this.isValid ? possiblyCachedWeekData(this).weekNumber : NaN;
          }

          /**
           * Get the day of the week.
           * 1 is Monday and 7 is Sunday
           * @see https://en.wikipedia.org/wiki/ISO_week_date
           * @example DateTime.local(2014, 11, 31).weekday //=> 4
           * @return {number}
           */

        }, {
          key: 'weekday',
          get: function get$$1() {
            return this.isValid ? possiblyCachedWeekData(this).weekday : NaN;
          }

          /**
           * Get the ordinal (i.e. the day of the year)
           * @example DateTime.local(2017, 5, 25).ordinal //=> 145
           * @return {number|DateTime}
           */

        }, {
          key: 'ordinal',
          get: function get$$1() {
            return this.isValid ? Conversions.gregorianToOrdinal(this.c).ordinal : NaN;
          }

          /**
           * Get the human readable short month name, such as 'Oct'.
           * Defaults to the system's locale if no locale has been specified
           * @example DateTime.local(2017, 10, 30).monthShort //=> Oct
           * @return {string}
           */

        }, {
          key: 'monthShort',
          get: function get$$1() {
            return this.isValid ? Info.months('short', { locale: this.locale })[this.month - 1] : null;
          }

          /**
           * Get the human readable long month name, such as 'October'.
           * Defaults to the system's locale if no locale has been specified
           * @example DateTime.local(2017, 10, 30).monthLong //=> October
           * @return {string}
           */

        }, {
          key: 'monthLong',
          get: function get$$1() {
            return this.isValid ? Info.months('long', { locale: this.locale })[this.month - 1] : null;
          }

          /**
           * Get the human readable short weekday, such as 'Mon'.
           * Defaults to the system's locale if no locale has been specified
           * @example DateTime.local(2017, 10, 30).weekdayShort //=> Mon
           * @return {string}
           */

        }, {
          key: 'weekdayShort',
          get: function get$$1() {
            return this.isValid ? Info.weekdays('short', { locale: this.locale })[this.weekday - 1] : null;
          }

          /**
           * Get the human readable long weekday, such as 'Monday'.
           * Defaults to the system's locale if no locale has been specified
           * @example DateTime.local(2017, 10, 30).weekdayLong //=> Monday
           * @return {string}
           */

        }, {
          key: 'weekdayLong',
          get: function get$$1() {
            return this.isValid ? Info.weekdays('long', { locale: this.locale })[this.weekday - 1] : null;
          }

          /**
           * Get the UTC offset of this DateTime in minutes
           * @example DateTime.local().offset //=> -240
           * @example DateTime.utc().offset //=> 0
           * @return {number}
           */

        }, {
          key: 'offset',
          get: function get$$1() {
            return this.isValid ? this.zone.offset(this.ts) : NaN;
          }

          /**
           * Get the short human name for the zone's current offset, for example "EST" or "EDT".
           * Defaults to the system's locale if no locale has been specified
           * @return {String}
           */

        }, {
          key: 'offsetNameShort',
          get: function get$$1() {
            if (this.isValid) {
              return this.zone.offsetName(this.ts, {
                format: 'short',
                locale: this.locale
              });
            } else {
              return null;
            }
          }

          /**
           * Get the long human name for the zone's current offset, for example "Eastern Standard Time" or "Eastern Daylight Time".
           * Defaults to the system's locale if no locale has been specified
           * @return {String}
           */

        }, {
          key: 'offsetNameLong',
          get: function get$$1() {
            if (this.isValid) {
              return this.zone.offsetName(this.ts, {
                format: 'long',
                locale: this.locale
              });
            } else {
              return null;
            }
          }

          /**
           * Get whether this zone's offset ever changes, as in a DST.
           * @return {boolean}
           */

        }, {
          key: 'isOffsetFixed',
          get: function get$$1() {
            return this.zone.universal;
          }

          /**
           * Get whether the DateTime is in a DST.
           * @return {boolean}
           */

        }, {
          key: 'isInDST',
          get: function get$$1() {
            if (this.isOffsetFixed) {
              return false;
            } else {
              return this.offset > this.set({ month: 1 }).offset || this.offset > this.set({ month: 5 }).offset;
            }
          }

          /**
           * Returns true if this DateTime is in a leap year, false otherwise
           * @example DateTime.local(2016).isInLeapYear //=> true
           * @example DateTime.local(2013).isInLeapYear //=> false
           * @return {boolean}
           */

        }, {
          key: 'isInLeapYear',
          get: function get$$1() {
            return Util.isLeapYear(this.year);
          }

          /**
           * Returns the number of days in this DateTime's month
           * @example DateTime.local(2016, 2).daysInMonth //=> 29
           * @example DateTime.local(2016, 3).daysInMonth //=> 31
           * @return {number}
           */

        }, {
          key: 'daysInMonth',
          get: function get$$1() {
            return Util.daysInMonth(this.year, this.month);
          }

          /**
           * Returns the number of days in this DateTime's year
           * @example DateTime.local(2016).daysInYear //=> 366
           * @example DateTime.local(2013).daysInYear //=> 365
           * @return {number}
           */

        }, {
          key: 'daysInYear',
          get: function get$$1() {
            return this.isValid ? Util.daysInYear(this.year) : NaN;
          }
        }], [{
          key: 'local',
          value: function local(year, month, day, hour, minute, second, millisecond) {
            if (Util.isUndefined(year)) {
              return new DateTime({ ts: Settings.now() });
            } else {
              return quickDT({
                year: year,
                month: month,
                day: day,
                hour: hour,
                minute: minute,
                second: second,
                millisecond: millisecond
              }, Settings.defaultZone);
            }
          }

          /**
           * Create a DateTime in UTC
           * @param {number} year - The calendar year. If omitted (as in, call `utc()` with no arguments), the current time will be used
           * @param {number} [month=1] - The month, 1-indexed
           * @param {number} [day=1] - The day of the month
           * @param {number} [hour=0] - The hour of the day, in 24-hour time
           * @param {number} [minute=0] - The minute of the hour, i.e. a number between 0 and 59
           * @param {number} [second=0] - The second of the minute, i.e. a number between 0 and 59
           * @param {number} [millisecond=0] - The millisecond of the second, i.e. a number between 0 and 999
           * @example DateTime.utc()                            //~> now
           * @example DateTime.utc(2017)                        //~> 2017-01-01T00:00:00Z
           * @example DateTime.utc(2017, 3)                     //~> 2017-03-01T00:00:00Z
           * @example DateTime.utc(2017, 3, 12)                 //~> 2017-03-12T00:00:00Z
           * @example DateTime.utc(2017, 3, 12, 5)              //~> 2017-03-12T05:00:00Z
           * @example DateTime.utc(2017, 3, 12, 5, 45)          //~> 2017-03-12T05:45:00Z
           * @example DateTime.utc(2017, 3, 12, 5, 45, 10)      //~> 2017-03-12T05:45:10Z
           * @example DateTime.utc(2017, 3, 12, 5, 45, 10, 765) //~> 2017-03-12T05:45:10.675Z
           * @return {DateTime}
           */

        }, {
          key: 'utc',
          value: function utc(year, month, day, hour, minute, second, millisecond) {
            if (Util.isUndefined(year)) {
              return new DateTime({
                ts: Settings.now(),
                zone: FixedOffsetZone.utcInstance
              });
            } else {
              return quickDT({
                year: year,
                month: month,
                day: day,
                hour: hour,
                minute: minute,
                second: second,
                millisecond: millisecond
              }, FixedOffsetZone.utcInstance);
            }
          }

          /**
           * Create an DateTime from a Javascript Date object. Uses the default zone.
           * @param {Date} date - a Javascript Date object
           * @param {Object} options - configuration options for the DateTime
           * @param {string|Zone} [options.zone='local'] - the zone to place the DateTime into
           * @return {DateTime}
           */

        }, {
          key: 'fromJSDate',
          value: function fromJSDate(date) {
            var options = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            return new DateTime({
              ts: Util.isDate(date) ? date.valueOf() : NaN,
              zone: Util.normalizeZone(options.zone),
              loc: Locale.fromObject(options)
            });
          }

          /**
           * Create an DateTime from a count of epoch milliseconds. Uses the default zone.
           * @param {number} milliseconds - a number of milliseconds since 1970 UTC
           * @param {Object} options - configuration options for the DateTime
           * @param {string|Zone} [options.zone='local'] - the zone to place the DateTime into
           * @param {string} [options.locale] - a locale to set on the resulting DateTime instance
           * @param {string} options.outputCalendar - the output calendar to set on the resulting DateTime instance
           * @param {string} options.numberingSystem - the numbering system to set on the resulting DateTime instance
           * @return {DateTime}
           */

        }, {
          key: 'fromMillis',
          value: function fromMillis(milliseconds) {
            var options = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            return new DateTime({
              ts: milliseconds,
              zone: Util.normalizeZone(options.zone),
              loc: Locale.fromObject(options)
            });
          }

          /**
           * Create an DateTime from a Javascript object with keys like 'year' and 'hour' with reasonable defaults.
           * @param {Object} obj - the object to create the DateTime from
           * @param {number} obj.year - a year, such as 1987
           * @param {number} obj.month - a month, 1-12
           * @param {number} obj.day - a day of the month, 1-31, depending on the month
           * @param {number} obj.ordinal - day of the year, 1-365 or 366
           * @param {number} obj.weekYear - an ISO week year
           * @param {number} obj.weekNumber - an ISO week number, between 1 and 52 or 53, depending on the year
           * @param {number} obj.weekday - an ISO weekday, 1-7, where 1 is Monday and 7 is Sunday
           * @param {number} obj.hour - hour of the day, 0-23
           * @param {number} obj.minute - minute of the hour, 0-59
           * @param {number} obj.second - second of the minute, 0-59
           * @param {number} obj.millisecond - millisecond of the second, 0-999
           * @param {string|Zone} [obj.zone='local'] - interpret the numbers in the context of a particular zone. Can take any value taken as the first argument to setZone()
           * @param {string} [obj.locale='en-US'] - a locale to set on the resulting DateTime instance
           * @param {string} obj.outputCalendar - the output calendar to set on the resulting DateTime instance
           * @param {string} obj.numberingSystem - the numbering system to set on the resulting DateTime instance
           * @example DateTime.fromObject({ year: 1982, month: 5, day: 25}).toISODate() //=> '1982-05-25'
           * @example DateTime.fromObject({ year: 1982 }).toISODate() //=> '1982-01-01T00'
           * @example DateTime.fromObject({ hour: 10, minute: 26, second: 6 }) //~> today at 10:26:06
           * @example DateTime.fromObject({ hour: 10, minute: 26, second: 6, zone: 'utc' }),
           * @example DateTime.fromObject({ hour: 10, minute: 26, second: 6, zone: 'local' })
           * @example DateTime.fromObject({ hour: 10, minute: 26, second: 6, zone: 'America/New_York' })
           * @example DateTime.fromObject({ weekYear: 2016, weekNumber: 2, weekday: 3 }).toISODate() //=> '2016-01-13'
           * @return {DateTime}
           */

        }, {
          key: 'fromObject',
          value: function fromObject(obj) {
            var zoneToUse = Util.normalizeZone(obj.zone);
            if (!zoneToUse.isValid) {
              return DateTime.invalid(UNSUPPORTED_ZONE);
            }

            var tsNow = Settings.now(),
                offsetProvis = zoneToUse.offset(tsNow),
                normalized = Util.normalizeObject(obj, normalizeUnit, true),
                containsOrdinal = !Util.isUndefined(normalized.ordinal),
                containsGregorYear = !Util.isUndefined(normalized.year),
                containsGregorMD = !Util.isUndefined(normalized.month) || !Util.isUndefined(normalized.day),
                containsGregor = containsGregorYear || containsGregorMD,
                definiteWeekDef = normalized.weekYear || normalized.weekNumber,
                loc = Locale.fromObject(obj);

            // cases:
            // just a weekday -> this week's instance of that weekday, no worries
            // (gregorian data or ordinal) + (weekYear or weekNumber) -> error
            // (gregorian month or day) + ordinal -> error
            // otherwise just use weeks or ordinals or gregorian, depending on what's specified

            if ((containsGregor || containsOrdinal) && definiteWeekDef) {
              throw new ConflictingSpecificationError("Can't mix weekYear/weekNumber units with year/month/day or ordinals");
            }

            if (containsGregorMD && containsOrdinal) {
              throw new ConflictingSpecificationError("Can't mix ordinal dates with month/day");
            }

            var useWeekData = definiteWeekDef || normalized.weekday && !containsGregor;

            // configure ourselves to deal with gregorian dates or week stuff
            var units = void 0,
                defaultValues = void 0,
                objNow = tsToObj(tsNow, offsetProvis);
            if (useWeekData) {
              units = orderedWeekUnits;
              defaultValues = defaultWeekUnitValues;
              objNow = Conversions.gregorianToWeek(objNow);
            } else if (containsOrdinal) {
              units = orderedOrdinalUnits;
              defaultValues = defaultOrdinalUnitValues;
              objNow = Conversions.gregorianToOrdinal(objNow);
            } else {
              units = orderedUnits;
              defaultValues = defaultUnitValues;
            }

            // set default values for missing stuff
            var foundFirst = false;
            var _iteratorNormalCompletion2 = true;
            var _didIteratorError2 = false;
            var _iteratorError2 = undefined;

            try {
              for (var _iterator2 = units[Symbol.iterator](), _step2; !(_iteratorNormalCompletion2 = (_step2 = _iterator2.next()).done); _iteratorNormalCompletion2 = true) {
                var u = _step2.value;

                var v = normalized[u];
                if (!Util.isUndefined(v)) {
                  foundFirst = true;
                } else if (foundFirst) {
                  normalized[u] = defaultValues[u];
                } else {
                  normalized[u] = objNow[u];
                }
              }

              // make sure the values we have are in range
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

            var higherOrderInvalid = useWeekData ? Conversions.hasInvalidWeekData(normalized) : containsOrdinal ? Conversions.hasInvalidOrdinalData(normalized) : Conversions.hasInvalidGregorianData(normalized),
                invalidReason = higherOrderInvalid || Conversions.hasInvalidTimeData(normalized);

            if (invalidReason) {
              return DateTime.invalid(invalidReason);
            }

            // compute the actual time
            var gregorian = useWeekData ? Conversions.weekToGregorian(normalized) : containsOrdinal ? Conversions.ordinalToGregorian(normalized) : normalized,
                _objToTS5 = objToTS(gregorian, offsetProvis, zoneToUse),
                _objToTS6 = slicedToArray(_objToTS5, 2),
                tsFinal = _objToTS6[0],
                offsetFinal = _objToTS6[1],
                inst = new DateTime({
              ts: tsFinal,
              zone: zoneToUse,
              o: offsetFinal,
              loc: loc
            });

            // gregorian data + weekday serves only to validate
            if (normalized.weekday && containsGregor && obj.weekday !== inst.weekday) {
              return DateTime.invalid('mismatched weekday');
            }

            return inst;
          }

          /**
           * Create a DateTime from an ISO 8601 string
           * @param {string} text - the ISO string
           * @param {Object} opts - options to affect the creation
           * @param {string|Zone} [opts.zone='local'] - use this zone if no offset is specified in the input string itself. Will also convert the time to this zone
           * @param {boolean} [opts.setZone=false] - override the zone with a fixed-offset zone specified in the string itself, if it specifies one
           * @param {string} [opts.locale='en-US'] - a locale to set on the resulting DateTime instance
           * @param {string} opts.outputCalendar - the output calendar to set on the resulting DateTime instance
           * @param {string} opts.numberingSystem - the numbering system to set on the resulting DateTime instance
           * @example DateTime.fromISO('2016-05-25T09:08:34.123')
           * @example DateTime.fromISO('2016-05-25T09:08:34.123+06:00')
           * @example DateTime.fromISO('2016-05-25T09:08:34.123+06:00', {setZone: true})
           * @example DateTime.fromISO('2016-05-25T09:08:34.123', {zone: 'utc')
           * @example DateTime.fromISO('2016-W05-4')
           * @return {DateTime}
           */

        }, {
          key: 'fromISO',
          value: function fromISO(text) {
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            var _RegexParser$parseISO = RegexParser.parseISODate(text),
                _RegexParser$parseISO2 = slicedToArray(_RegexParser$parseISO, 2),
                vals = _RegexParser$parseISO2[0],
                parsedZone = _RegexParser$parseISO2[1];

            return parseDataToDateTime(vals, parsedZone, opts);
          }

          /**
           * Create a DateTime from an RFC 2822 string
           * @param {string} text - the RFC 2822 string
           * @param {Object} opts - options to affect the creation
           * @param {string|Zone} [opts.zone='local'] - convert the time to this zone. Since the offset is always specified in the string itself, this has no effect on the interpretation of string, merely the zone the resulting DateTime is expressed in.
           * @param {boolean} [opts.setZone=false] - override the zone with a fixed-offset zone specified in the string itself, if it specifies one
           * @param {string} [opts.locale='en-US'] - a locale to set on the resulting DateTime instance
           * @param {string} opts.outputCalendar - the output calendar to set on the resulting DateTime instance
           * @param {string} opts.numberingSystem - the numbering system to set on the resulting DateTime instance
           * @example DateTime.fromRFC2822('25 Nov 2016 13:23:12 GMT')
           * @example DateTime.fromRFC2822('Tue, 25 Nov 2016 13:23:12 +0600')
           * @example DateTime.fromRFC2822('25 Nov 2016 13:23 Z')
           * @return {DateTime}
           */

        }, {
          key: 'fromRFC2822',
          value: function fromRFC2822(text) {
            var opts = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            var _RegexParser$parseRFC = RegexParser.parseRFC2822Date(text),
                _RegexParser$parseRFC2 = slicedToArray(_RegexParser$parseRFC, 2),
                vals = _RegexParser$parseRFC2[0],
                parsedZone = _RegexParser$parseRFC2[1];

            return parseDataToDateTime(vals, parsedZone, opts);
          }

          /**
           * Create a DateTime from an HTTP header date
           * @see https://www.w3.org/Protocols/rfc2616/rfc2616-sec3.html#sec3.3.1
           * @param {string} text - the HTTP header date
           * @param {object} options - options to affect the creation
           * @param {string|Zone} [options.zone='local'] - convert the time to this zone. Since HTTP dates are always in UTC, this has no effect on the interpretation of string, merely the zone the resulting DateTime is expressed in.
           * @param {boolean} [options.setZone=false] - override the zone with the fixed-offset zone specified in the string. For HTTP dates, this is always UTC, so this option is equivalent to setting the `zone` option to 'utc', but this option is included for consistency with similar methods.
           * @param {string} [options.locale='en-US'] - a locale to set on the resulting DateTime instance
           * @param {string} options.outputCalendar - the output calendar to set on the resulting DateTime instance
           * @param {string} options.numberingSystem - the numbering system to set on the resulting DateTime instance
           * @example DateTime.fromHTTP('Sun, 06 Nov 1994 08:49:37 GMT')
           * @example DateTime.fromHTTP('Sunday, 06-Nov-94 08:49:37 GMT')
           * @example DateTime.fromHTTP('Sun Nov  6 08:49:37 1994')
           * @return {DateTime}
           */

        }, {
          key: 'fromHTTP',
          value: function fromHTTP(text) {
            var options = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            var _RegexParser$parseHTT = RegexParser.parseHTTPDate(text),
                _RegexParser$parseHTT2 = slicedToArray(_RegexParser$parseHTT, 2),
                vals = _RegexParser$parseHTT2[0],
                parsedZone = _RegexParser$parseHTT2[1];

            return parseDataToDateTime(vals, parsedZone, options);
          }

          /**
           * Create a DateTime from an input string and format string
           * Defaults to en-US if no locale has been specified, regardless of the system's locale
           * @param {string} text - the string to parse
           * @param {string} fmt - the format the string is expected to be in (see description)
           * @param {Object} options - options to affect the creation
           * @param {string|Zone} [options.zone='local'] - use this zone if no offset is specified in the input string itself. Will also convert the DateTime to this zone
           * @param {boolean} [options.setZone=false] - override the zone with a zone specified in the string itself, if it specifies one
           * @param {string} [options.locale='en-US'] - a locale string to use when parsing. Will also set the DateTime to this locale
           * @param {string} options.numberingSystem - the numbering system to use when parsing. Will also set the resulting DateTime to this numbering system
           * @param {string} options.outputCalendar - the output calendar to set on the resulting DateTime instance
           * @return {DateTime}
           */

        }, {
          key: 'fromString',
          value: function fromString(text, fmt) {
            var options = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : {};

            if (Util.isUndefined(text) || Util.isUndefined(fmt)) {
              throw new InvalidArgumentError('fromString requires an input string and a format');
            }

            var _options$locale = options.locale,
                locale = _options$locale === undefined ? null : _options$locale,
                _options$numberingSys = options.numberingSystem,
                numberingSystem = _options$numberingSys === undefined ? null : _options$numberingSys,
                parser = new TokenParser(Locale.fromOpts({ locale: locale, numberingSystem: numberingSystem, defaultToEN: true })),
                _parser$parseDateTime = parser.parseDateTime(text, fmt),
                _parser$parseDateTime2 = slicedToArray(_parser$parseDateTime, 3),
                vals = _parser$parseDateTime2[0],
                parsedZone = _parser$parseDateTime2[1],
                invalidReason = _parser$parseDateTime2[2];

            if (invalidReason) {
              return DateTime.invalid(invalidReason);
            } else {
              return parseDataToDateTime(vals, parsedZone, options);
            }
          }

          /**
           * Create a DateTime from a SQL date, time, or datetime
           * Defaults to en-US if no locale has been specified, regardless of the system's locale
           * @param {string} text - the string to parse
           * @param {Object} options - options to affect the creation
           * @param {string|Zone} [options.zone='local'] - use this zone if no offset is specified in the input string itself. Will also convert the DateTime to this zone
           * @param {boolean} [options.setZone=false] - override the zone with a zone specified in the string itself, if it specifies one
           * @param {string} [options.locale='en-US'] - a locale string to use when parsing. Will also set the DateTime to this locale
           * @param {string} options.numberingSystem - the numbering system to use when parsing. Will also set the resulting DateTime to this numbering system
           * @param {string} options.outputCalendar - the output calendar to set on the resulting DateTime instance
           * @example DateTime.fromSQL('2017-05-15')
           * @example DateTime.fromSQL('2017-05-15 09:12:34')
           * @example DateTime.fromSQL('2017-05-15 09:12:34.342')
           * @example DateTime.fromSQL('2017-05-15 09:12:34.342+06:00')
           * @example DateTime.fromSQL('2017-05-15 09:12:34.342 America/Los_Angeles')
           * @example DateTime.fromSQL('2017-05-15 09:12:34.342 America/Los_Angeles', { setZone: true })
           * @example DateTime.fromSQL('2017-05-15 09:12:34.342', { zone: 'America/Los_Angeles' })
           * @example DateTime.fromSQL('09:12:34.342')
           * @return {DateTime}
           */

        }, {
          key: 'fromSQL',
          value: function fromSQL(text) {
            var options = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : {};

            var _RegexParser$parseSQL = RegexParser.parseSQL(text),
                _RegexParser$parseSQL2 = slicedToArray(_RegexParser$parseSQL, 2),
                vals = _RegexParser$parseSQL2[0],
                parsedZone = _RegexParser$parseSQL2[1];

            return parseDataToDateTime(vals, parsedZone, options);
          }

          /**
           * Create an invalid DateTime.
           * @return {DateTime}
           */

        }, {
          key: 'invalid',
          value: function invalid(reason) {
            if (!reason) {
              throw new InvalidArgumentError('need to specify a reason the DateTime is invalid');
            }
            if (Settings.throwOnInvalid) {
              throw new InvalidDateTimeError(reason);
            } else {
              return new DateTime({ invalidReason: reason });
            }
          }
        }, {
          key: 'min',
          value: function min() {
            for (var _len = arguments.length, dateTimes = Array(_len), _key = 0; _key < _len; _key++) {
              dateTimes[_key] = arguments[_key];
            }

            return Util.bestBy(dateTimes, function (i) {
              return i.valueOf();
            }, Math.min);
          }

          /**
           * Return the max of several date times
           * @param {...DateTime} dateTimes - the DateTimes from which to choose the maximum
           * @return {DateTime}
           */

        }, {
          key: 'max',
          value: function max() {
            for (var _len2 = arguments.length, dateTimes = Array(_len2), _key2 = 0; _key2 < _len2; _key2++) {
              dateTimes[_key2] = arguments[_key2];
            }

            return Util.bestBy(dateTimes, function (i) {
              return i.valueOf();
            }, Math.max);
          }

          // MISC

          /**
           * Explain how a string would be parsed by fromString()
           * @param {string} text - the string to parse
           * @param {string} fmt - the format the string is expected to be in (see description)
           * @param {object} options - options taken by fromString()
           * @return {object}
           */

        }, {
          key: 'fromStringExplain',
          value: function fromStringExplain(text, fmt) {
            var options = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : {};

            var parser = new TokenParser(Locale.fromOpts(options));
            return parser.explainParse(text, fmt);
          }

          // FORMAT PRESETS

          /**
           * {@link toLocaleString} format like 10/14/1983
           */

        }, {
          key: 'DATE_SHORT',
          get: function get$$1() {
            return Formats.DATE_SHORT;
          }

          /**
           * {@link toLocaleString} format like 'Oct 14, 1983'
           */

        }, {
          key: 'DATE_MED',
          get: function get$$1() {
            return Formats.DATE_MED;
          }

          /**
           * {@link toLocaleString} format like 'October 14, 1983'
           */

        }, {
          key: 'DATE_FULL',
          get: function get$$1() {
            return Formats.DATE_FULL;
          }

          /**
           * {@link toLocaleString} format like 'Tuesday, October 14, 1983'
           */

        }, {
          key: 'DATE_HUGE',
          get: function get$$1() {
            return Formats.DATE_HUGE;
          }

          /**
           * {@link toLocaleString} format like '09:30 AM'. Only 12-hour if the locale is.
           */

        }, {
          key: 'TIME_SIMPLE',
          get: function get$$1() {
            return Formats.TIME_SIMPLE;
          }

          /**
           * {@link toLocaleString} format like '09:30:23 AM'. Only 12-hour if the locale is.
           */

        }, {
          key: 'TIME_WITH_SECONDS',
          get: function get$$1() {
            return Formats.TIME_WITH_SECONDS;
          }

          /**
           * {@link toLocaleString} format like '09:30:23 AM EDT'. Only 12-hour if the locale is.
           */

        }, {
          key: 'TIME_WITH_SHORT_OFFSET',
          get: function get$$1() {
            return Formats.TIME_WITH_SHORT_OFFSET;
          }

          /**
           * {@link toLocaleString} format like '09:30:23 AM Eastern Daylight Time'. Only 12-hour if the locale is.
           */

        }, {
          key: 'TIME_WITH_LONG_OFFSET',
          get: function get$$1() {
            return Formats.TIME_WITH_LONG_OFFSET;
          }

          /**
           * {@link toLocaleString} format like '09:30', always 24-hour.
           */

        }, {
          key: 'TIME_24_SIMPLE',
          get: function get$$1() {
            return Formats.TIME_24_SIMPLE;
          }

          /**
           * {@link toLocaleString} format like '09:30:23', always 24-hour.
           */

        }, {
          key: 'TIME_24_WITH_SECONDS',
          get: function get$$1() {
            return Formats.TIME_24_WITH_SECONDS;
          }

          /**
           * {@link toLocaleString} format like '09:30:23 EDT', always 24-hour.
           */

        }, {
          key: 'TIME_24_WITH_SHORT_OFFSET',
          get: function get$$1() {
            return Formats.TIME_24_WITH_SHORT_OFFSET;
          }

          /**
           * {@link toLocaleString} format like '09:30:23 Eastern Daylight Time', always 24-hour.
           */

        }, {
          key: 'TIME_24_WITH_LONG_OFFSET',
          get: function get$$1() {
            return Formats.TIME_24_WITH_LONG_OFFSET;
          }

          /**
           * {@link toLocaleString} format like '10/14/1983, 9:30 AM'. Only 12-hour if the locale is.
           */

        }, {
          key: 'DATETIME_SHORT',
          get: function get$$1() {
            return Formats.DATETIME_SHORT;
          }

          /**
           * {@link toLocaleString} format like '10/14/1983, 9:30:33 AM'. Only 12-hour if the locale is.
           */

        }, {
          key: 'DATETIME_SHORT_WITH_SECONDS',
          get: function get$$1() {
            return Formats.DATETIME_SHORT_WITH_SECONDS;
          }

          /**
           * {@link toLocaleString} format like 'Oct 14, 1983, 9:30 AM'. Only 12-hour if the locale is.
           */

        }, {
          key: 'DATETIME_MED',
          get: function get$$1() {
            return Formats.DATETIME_MED;
          }

          /**
           * {@link toLocaleString} format like 'Oct 14, 1983, 9:30:33 AM'. Only 12-hour if the locale is.
           */

        }, {
          key: 'DATETIME_MED_WITH_SECONDS',
          get: function get$$1() {
            return Formats.DATETIME_MED_WITH_SECONDS;
          }

          /**
           * {@link toLocaleString} format like 'October 14, 1983, 9:30 AM EDT'. Only 12-hour if the locale is.
           */

        }, {
          key: 'DATETIME_FULL',
          get: function get$$1() {
            return Formats.DATETIME_FULL;
          }

          /**
           * {@link toLocaleString} format like 'October 14, 1983, 9:303 AM EDT'. Only 12-hour if the locale is.
           */

        }, {
          key: 'DATETIME_FULL_WITH_SECONDS',
          get: function get$$1() {
            return Formats.DATETIME_FULL_WITH_SECONDS;
          }

          /**
           * {@link toLocaleString} format like 'Friday, October 14, 1983, 9:30 AM Eastern Daylight Time'. Only 12-hour if the locale is.
           */

        }, {
          key: 'DATETIME_HUGE',
          get: function get$$1() {
            return Formats.DATETIME_HUGE;
          }

          /**
           * {@link toLocaleString} format like 'Friday, October 14, 1983, 9:30:33 AM Eastern Daylight Time'. Only 12-hour if the locale is.
           */

        }, {
          key: 'DATETIME_HUGE_WITH_SECONDS',
          get: function get$$1() {
            return Formats.DATETIME_HUGE_WITH_SECONDS;
          }
        }]);
        return DateTime;
      }();

      exports.DateTime = DateTime;
      exports.Duration = Duration;
      exports.Interval = Interval;
      exports.Info = Info;
      exports.Zone = Zone;
      exports.Settings = Settings;
    }, {}], 23: [function (require, module, exports) {
      // shim for using process in browser
      var process = module.exports = {};

      // cached from whatever global is present so that test runners that stub it
      // don't break things.  But we need to wrap it in a try catch in case it is
      // wrapped in strict mode code which doesn't define any globals.  It's inside a
      // function because try/catches deoptimize in certain engines.

      var cachedSetTimeout;
      var cachedClearTimeout;

      function defaultSetTimout() {
        throw new Error('setTimeout has not been defined');
      }
      function defaultClearTimeout() {
        throw new Error('clearTimeout has not been defined');
      }
      (function () {
        try {
          if (typeof setTimeout === 'function') {
            cachedSetTimeout = setTimeout;
          } else {
            cachedSetTimeout = defaultSetTimout;
          }
        } catch (e) {
          cachedSetTimeout = defaultSetTimout;
        }
        try {
          if (typeof clearTimeout === 'function') {
            cachedClearTimeout = clearTimeout;
          } else {
            cachedClearTimeout = defaultClearTimeout;
          }
        } catch (e) {
          cachedClearTimeout = defaultClearTimeout;
        }
      })();
      function runTimeout(fun) {
        if (cachedSetTimeout === setTimeout) {
          //normal enviroments in sane situations
          return setTimeout(fun, 0);
        }
        // if setTimeout wasn't available but was latter defined
        if ((cachedSetTimeout === defaultSetTimout || !cachedSetTimeout) && setTimeout) {
          cachedSetTimeout = setTimeout;
          return setTimeout(fun, 0);
        }
        try {
          // when when somebody has screwed with setTimeout but no I.E. maddness
          return cachedSetTimeout(fun, 0);
        } catch (e) {
          try {
            // When we are in I.E. but the script has been evaled so I.E. doesn't trust the global object when called normally
            return cachedSetTimeout.call(null, fun, 0);
          } catch (e) {
            // same as above but when it's a version of I.E. that must have the global object for 'this', hopfully our context correct otherwise it will throw a global error
            return cachedSetTimeout.call(this, fun, 0);
          }
        }
      }
      function runClearTimeout(marker) {
        if (cachedClearTimeout === clearTimeout) {
          //normal enviroments in sane situations
          return clearTimeout(marker);
        }
        // if clearTimeout wasn't available but was latter defined
        if ((cachedClearTimeout === defaultClearTimeout || !cachedClearTimeout) && clearTimeout) {
          cachedClearTimeout = clearTimeout;
          return clearTimeout(marker);
        }
        try {
          // when when somebody has screwed with setTimeout but no I.E. maddness
          return cachedClearTimeout(marker);
        } catch (e) {
          try {
            // When we are in I.E. but the script has been evaled so I.E. doesn't  trust the global object when called normally
            return cachedClearTimeout.call(null, marker);
          } catch (e) {
            // same as above but when it's a version of I.E. that must have the global object for 'this', hopfully our context correct otherwise it will throw a global error.
            // Some versions of I.E. have different rules for clearTimeout vs setTimeout
            return cachedClearTimeout.call(this, marker);
          }
        }
      }
      var queue = [];
      var draining = false;
      var currentQueue;
      var queueIndex = -1;

      function cleanUpNextTick() {
        if (!draining || !currentQueue) {
          return;
        }
        draining = false;
        if (currentQueue.length) {
          queue = currentQueue.concat(queue);
        } else {
          queueIndex = -1;
        }
        if (queue.length) {
          drainQueue();
        }
      }

      function drainQueue() {
        if (draining) {
          return;
        }
        var timeout = runTimeout(cleanUpNextTick);
        draining = true;

        var len = queue.length;
        while (len) {
          currentQueue = queue;
          queue = [];
          while (++queueIndex < len) {
            if (currentQueue) {
              currentQueue[queueIndex].run();
            }
          }
          queueIndex = -1;
          len = queue.length;
        }
        currentQueue = null;
        draining = false;
        runClearTimeout(timeout);
      }

      process.nextTick = function (fun) {
        var args = new Array(arguments.length - 1);
        if (arguments.length > 1) {
          for (var i = 1; i < arguments.length; i++) {
            args[i - 1] = arguments[i];
          }
        }
        queue.push(new Item(fun, args));
        if (queue.length === 1 && !draining) {
          runTimeout(drainQueue);
        }
      };

      // v8 likes predictible objects
      function Item(fun, array) {
        this.fun = fun;
        this.array = array;
      }
      Item.prototype.run = function () {
        this.fun.apply(null, this.array);
      };
      process.title = 'browser';
      process.browser = true;
      process.env = {};
      process.argv = [];
      process.version = ''; // empty string to avoid regexp issues
      process.versions = {};

      function noop() {}

      process.on = noop;
      process.addListener = noop;
      process.once = noop;
      process.off = noop;
      process.removeListener = noop;
      process.removeAllListeners = noop;
      process.emit = noop;
      process.prependListener = noop;
      process.prependOnceListener = noop;

      process.listeners = function (name) {
        return [];
      };

      process.binding = function (name) {
        throw new Error('process.binding is not supported');
      };

      process.cwd = function () {
        return '/';
      };
      process.chdir = function (dir) {
        throw new Error('process.chdir is not supported');
      };
      process.umask = function () {
        return 0;
      };
    }, {}], 24: [function (require, module, exports) {
      /*
      Copyright (c) 2010,2011,2012,2013,2014 Morgan Roderick http://roderick.dk
      License: MIT - http://mrgnrdrck.mit-license.org
      
      https://github.com/mroderick/PubSubJS
      */
      (function (root, factory) {
        'use strict';

        var PubSub = {};
        root.PubSub = PubSub;
        factory(PubSub);

        // AMD support
        if (typeof define === 'function' && define.amd) {
          define(function () {
            return PubSub;
          });

          // CommonJS and Node.js module support
        } else if ((typeof exports === "undefined" ? "undefined" : _typeof2(exports)) === 'object') {
          if (module !== undefined && module.exports) {
            exports = module.exports = PubSub; // Node.js specific `module.exports`
          }
          exports.PubSub = PubSub; // CommonJS module 1.1.1 spec
          module.exports = exports = PubSub; // CommonJS
        }
      })((typeof window === "undefined" ? "undefined" : _typeof2(window)) === 'object' && window || this, function (PubSub) {
        'use strict';

        var messages = {},
            lastUid = -1;

        function hasKeys(obj) {
          var key;

          for (key in obj) {
            if (obj.hasOwnProperty(key)) {
              return true;
            }
          }
          return false;
        }

        /**
         *	Returns a function that throws the passed exception, for use as argument for setTimeout
         *	@param { Object } ex An Error object
         */
        function throwException(ex) {
          return function reThrowException() {
            throw ex;
          };
        }

        function callSubscriberWithDelayedExceptions(subscriber, message, data) {
          try {
            subscriber(message, data);
          } catch (ex) {
            setTimeout(throwException(ex), 0);
          }
        }

        function callSubscriberWithImmediateExceptions(subscriber, message, data) {
          subscriber(message, data);
        }

        function deliverMessage(originalMessage, matchedMessage, data, immediateExceptions) {
          var subscribers = messages[matchedMessage],
              callSubscriber = immediateExceptions ? callSubscriberWithImmediateExceptions : callSubscriberWithDelayedExceptions,
              s;

          if (!messages.hasOwnProperty(matchedMessage)) {
            return;
          }

          for (s in subscribers) {
            if (subscribers.hasOwnProperty(s)) {
              callSubscriber(subscribers[s], originalMessage, data);
            }
          }
        }

        function createDeliveryFunction(message, data, immediateExceptions) {
          return function deliverNamespaced() {
            var topic = String(message),
                position = topic.lastIndexOf('.');

            // deliver the message as it is now
            deliverMessage(message, message, data, immediateExceptions);

            // trim the hierarchy and deliver message to each level
            while (position !== -1) {
              topic = topic.substr(0, position);
              position = topic.lastIndexOf('.');
              deliverMessage(message, topic, data, immediateExceptions);
            }
          };
        }

        function messageHasSubscribers(message) {
          var topic = String(message),
              found = Boolean(messages.hasOwnProperty(topic) && hasKeys(messages[topic])),
              position = topic.lastIndexOf('.');

          while (!found && position !== -1) {
            topic = topic.substr(0, position);
            position = topic.lastIndexOf('.');
            found = Boolean(messages.hasOwnProperty(topic) && hasKeys(messages[topic]));
          }

          return found;
        }

        function publish(message, data, sync, immediateExceptions) {
          var deliver = createDeliveryFunction(message, data, immediateExceptions),
              hasSubscribers = messageHasSubscribers(message);

          if (!hasSubscribers) {
            return false;
          }

          if (sync === true) {
            deliver();
          } else {
            setTimeout(deliver, 0);
          }
          return true;
        }

        /**
         *	PubSub.publish( message[, data] ) -> Boolean
         *	- message (String): The message to publish
         *	- data: The data to pass to subscribers
         *	Publishes the the message, passing the data to it's subscribers
        **/
        PubSub.publish = function (message, data) {
          return publish(message, data, false, PubSub.immediateExceptions);
        };

        /**
         *	PubSub.publishSync( message[, data] ) -> Boolean
         *	- message (String): The message to publish
         *	- data: The data to pass to subscribers
         *	Publishes the the message synchronously, passing the data to it's subscribers
        **/
        PubSub.publishSync = function (message, data) {
          return publish(message, data, true, PubSub.immediateExceptions);
        };

        /**
         *	PubSub.subscribe( message, func ) -> String
         *	- message (String): The message to subscribe to
         *	- func (Function): The function to call when a new message is published
         *	Subscribes the passed function to the passed message. Every returned token is unique and should be stored if
         *	you need to unsubscribe
        **/
        PubSub.subscribe = function (message, func) {
          if (typeof func !== 'function') {
            return false;
          }

          // message is not registered yet
          if (!messages.hasOwnProperty(message)) {
            messages[message] = {};
          }

          // forcing token as String, to allow for future expansions without breaking usage
          // and allow for easy use as key names for the 'messages' object
          var token = 'uid_' + String(++lastUid);
          messages[message][token] = func;

          // return token for unsubscribing
          return token;
        };

        /* Public: Clears all subscriptions
         */
        PubSub.clearAllSubscriptions = function clearAllSubscriptions() {
          messages = {};
        };

        /*Public: Clear subscriptions by the topic
        */
        PubSub.clearSubscriptions = function clearSubscriptions(topic) {
          var m;
          for (m in messages) {
            if (messages.hasOwnProperty(m) && m.indexOf(topic) === 0) {
              delete messages[m];
            }
          }
        };

        /* Public: removes subscriptions.
         * When passed a token, removes a specific subscription.
         * When passed a function, removes all subscriptions for that function
         * When passed a topic, removes all subscriptions for that topic (hierarchy)
         *
         * value - A token, function or topic to unsubscribe.
         *
         * Examples
         *
         *		// Example 1 - unsubscribing with a token
         *		var token = PubSub.subscribe('mytopic', myFunc);
         *		PubSub.unsubscribe(token);
         *
         *		// Example 2 - unsubscribing with a function
         *		PubSub.unsubscribe(myFunc);
         *
         *		// Example 3 - unsubscribing a topic
         *		PubSub.unsubscribe('mytopic');
         */
        PubSub.unsubscribe = function (value) {
          var descendantTopicExists = function descendantTopicExists(topic) {
            var m;
            for (m in messages) {
              if (messages.hasOwnProperty(m) && m.indexOf(topic) === 0) {
                // a descendant of the topic exists:
                return true;
              }
            }

            return false;
          },
              isTopic = typeof value === 'string' && (messages.hasOwnProperty(value) || descendantTopicExists(value)),
              isToken = !isTopic && typeof value === 'string',
              isFunction = typeof value === 'function',
              result = false,
              m,
              message,
              t;

          if (isTopic) {
            PubSub.clearSubscriptions(value);
            return;
          }

          for (m in messages) {
            if (messages.hasOwnProperty(m)) {
              message = messages[m];

              if (isToken && message[value]) {
                delete message[value];
                result = value;
                // tokens are unique, so we can just stop here
                break;
              }

              if (isFunction) {
                for (t in message) {
                  if (message.hasOwnProperty(t) && message[t] === value) {
                    delete message[t];
                    result = true;
                  }
                }
              }
            }
          }

          return result;
        };
      });
    }, {}], 25: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var CircularHistogram_1 = require("./src/CircularHistogram");
      exports.CircularHistogram = CircularHistogram_1.CircularHistogram;
      var LinearHistogram_1 = require("./src/LinearHistogram");
      exports.LinearHistogram = LinearHistogram_1.LinearHistogram;
    }, { "./src/CircularHistogram": 26, "./src/LinearHistogram": 27 }], 26: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var SortedArray_1 = require("./SortedArray");
      var utils_1 = require("./utils");

      var CircularHistogram = function () {
        // Main constructor
        function CircularHistogram() {
          var maxBins = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 64;

          var _this5 = this;

          var modulo = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : Unit.radians;
          var bins = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : [];

          _classCallCheck(this, CircularHistogram);

          // The maximum number of bins to use to approximate the data distribution
          this.maxBins = 64;
          // Whether this is a weighted histogram. TODO: Not currently used.
          this.isWeighted = true;
          // Whether or not the histogram bins are allowed to dynamically adjust to the data.
          this.isAdaptive = true;
          // The total count/number of inserts. h_c = ∑_{i=1}^B m_i) (using notation from paper)
          this.itemCount = 0;
          // The observed range of the underlying distribution [min, max]
          this.limits = { min: undefined, max: undefined };
          // The angle or value at which inputs are 'wrapped'
          this.modulo = Unit.radians;
          this.maxBins = maxBins;
          this.modulo = modulo;
          this.bins = new SortedArray_1.default(bins, function (a, b) {
            return a.center < b.center ? -1 : a.center > b.center ? 1 : 0;
          });
          // Initialize properties external to bins with bin values/info
          this.bins.forEach(function (b) {
            _this5.itemCount += b.count;
            var item = _this5.fromRadians(b.center);
            _this5.limits.min = _this5.limits.min !== undefined ? Math.min(_this5.limits.min, item) : item;
            _this5.limits.max = _this5.limits.max !== undefined ? Math.max(_this5.limits.max, item) : item;
          });
        }
        // Get the number of bins.


        _createClass(CircularHistogram, [{
          key: "reset",

          // Reset the histogram values and bins.
          value: function reset() {
            this.itemCount = 0;
            var compareFunction = this.bins.compareFunction;
            this.bins = new SortedArray_1.default();
            this.bins.compareFunction = compareFunction;
            this.limits = { min: undefined, max: undefined };
          }
          // Get the min observed value

        }, {
          key: "min",
          value: function min() {
            return this.limits.min;
          }
          // Get the max observed values

        }, {
          key: "max",
          value: function max() {
            return this.limits.max;
          }
          // Get the approximate circular mean

        }, {
          key: "mean",
          value: function mean() {
            if (this.itemCount < 1) {
              return undefined;
            }
            // Computed sum of sin and cos of angular values
            var sum = this.bins.reduce(function (a, b) {
              return { sum: { sin: a.sum.sin + b.sum.sin, cos: a.sum.cos + b.sum.cos } };
            }, { sum: { sin: 0, cos: 0 } });
            var meanAngle = Math.atan2(sum.sum.sin / this.itemCount, sum.sum.cos / this.itemCount);
            return this.fromRadians(meanAngle);
          }
          // Get approximate circular variance.
          // TODO: Check if it is possible to `convert` this (i.e., does it make sense)?
          //
          // - References:
          //   - Zar, J H (2010). Biostatistical analysis. Prentice Hall. equ. 26.17/18

        }, {
          key: "variance",
          value: function variance() {
            if (this.itemCount < 2) {
              return undefined;
            }
            var length = this.resultantLength();
            return length !== undefined ? 1 - length : undefined;
          }
          // Get approximate angular variance.
          // TODO: Check if it is possible to `convert` this (i.e., does it make sense)?
          //
          // - References:
          //   - Zar, J H (2010). Biostatistical analysis. Prentice Hall. equ. 26.17/18

        }, {
          key: "angularVariance",
          value: function angularVariance() {
            if (this.itemCount < 2) {
              return undefined;
            }
            var variance = this.variance();
            return variance !== undefined ? 2 * variance : undefined;
          }
          // Get approximate circular standard deviation.
          //
          // Computes the circular standard deviation as defined by Mardia (1972): sqrt(-2 * ln(r)) where r is the mean
          // resultant length of the circular data.
          //
          // - References:
          //   - Mardia, K.V. (1972) Statistics of Directional Data. Academic Press, London, sec. 26.5, p. 617
          //   - Zar, J H (2010). Biostatistical analysis. Prentice Hall. sec. 26.5, p. 617

        }, {
          key: "standardDeviation",
          value: function standardDeviation() {
            if (this.itemCount < 2) {
              return undefined;
            }
            var length = this.resultantLength() || 0;
            return this.fromRadians(Math.sqrt(-2.0 * Math.log(length)));
          }
          // Get approximate angular standard deviation.
          // TODO: Check if it is possible to `convert` this (i.e., does it make sense)?

        }, {
          key: "angularStandardDeviation",
          value: function angularStandardDeviation() {
            if (this.itemCount < 2) {
              return undefined;
            }
            var angularVariance = this.angularVariance();
            return angularVariance !== undefined ? Math.sqrt(angularVariance) : undefined;
          }
          // Get approximate mean resultant length (aka vector strength).
          //
          // Each observation is treated as a unit vector, or point on the unit circle. The resultant vector of the
          // observations is found, and the length of the resultant vector divided by the sample size is returned.
          //
          // - References:
          //   - Fisher, Nicholas I. Statistical analysis of circular data. Cambridge University Press, 1995.
          //   - Jammalamadaka, S. Rao and SenGupta, A. (2001). Topics in Circular Statistics, Section 1.3, World Scientific
          //     Press, Singapore.
          //   - Berens, P. (2009). CircStat: A MATLAB Toolbox for Circular Statistics. Journal of Statistical Software,
          //     31(10), 1 - 21. doi:http://dx.doi.org/10.18637/jss.v031.i10
          //   - Zar, J H (2010). Biostatistical analysis. Prentice Hall.

        }, {
          key: "resultantLength",
          value: function resultantLength() {
            if (this.itemCount < 1) {
              return undefined;
            }
            // We compute the resultant vector length R = ||\hat{r}\\, where \hat{r} = 1 / N * \sum_i^n r_i, and
            // r_i = (cos \alpha_i, sin \alpha_i).
            // According to Berens (2009), the estimation of R is biased when binned data is used. This bias can be corrected
            // for by supplying the bin spacing d as a third optional argument and computing a correction factor (Zar 1999),
            // c = d / 2 * sin(d/2), and then setting R_c = c * R. Since we're storing a running total of sines and cosines,
            // we don't need to do this... but it might be useful for future reference.
            // Computed sum of sin and cos of angular values
            var sum = this.bins.reduce(function (a, b) {
              return { sum: { sin: a.sum.sin + b.sum.sin, cos: a.sum.cos + b.sum.cos } };
            }, { sum: { sin: 0, cos: 0 } });
            return Math.sqrt(Math.pow(sum.sum.sin, 2) + Math.pow(sum.sum.cos, 2)) / this.itemCount;
          }
        }, {
          key: "shortestDistance",
          value: function shortestDistance(from, to) {
            var halfScale = this.modulo / 2;
            var diff = this.normalizeHalf(from - to);
            if (diff > halfScale) {
              return diff - this.modulo;
            }
            return diff;
          }
          // Check if an input angle is between two other angles

        }, {
          key: "isBetween",
          value: function isBetween(value, start, stop) {
            var normalize = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : true;

            var angle = normalize ? this.toRadians(value) : value;
            var lower = normalize ? this.toRadians(start) : start;
            var upper = normalize ? this.toRadians(stop) : stop;
            if (lower < upper) {
              return lower <= angle && angle < upper;
            }
            return lower <= angle || angle < upper;
          }
          // Evaluate the approximated empirical probability density function at a given value.
          // - Description:
          //   See description for `density` method in LinearHistogram class, with the only difference being that we use
          //   a mixture of von Mises distributions with relevant mean (μ), and spread parameter (κ) here instead.

        }, {
          key: "density",
          value: function density(value) {
            var _this6 = this;

            var normalized = this.toRadians(value);
            // For itemCount < maxBins, we treat this as a discrete (rather than continuous) distribution, returning the
            // probability _mass_ function, rather than _density_ function.
            if (this.itemCount <= this.maxBins) {
              var nearest = this.nearestBin(normalized, false);
              if (nearest && Math.abs(this.shortestDistance(nearest.center, normalized)) < 1e-5) {
                return nearest.count / this.itemCount;
              } else {
                return 0.0;
              }
            }
            // TODO: Figure out why we need to take the sqrt of the maximum likelihood estimated kappa value?
            return this.bins.map(function (b) {
              return b.count / _this6.itemCount * utils_1.vonMisesDensity(normalized, b.center, Math.sqrt(b.spread));
            }).reduce(function (a, b) {
              return a + b;
            });
          }
          // Get the bin closest to a given input angle.

        }, {
          key: "nearestBin",
          value: function nearestBin(value) {
            var normalize = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : true;

            if (this.binCount < 1) {
              return undefined;
            }
            var normalized = normalize ? this.toRadians(value) : value;
            var bin = new Bin(normalized);
            var index = this.bins.indexFor(bin);
            var hiBin = this.bins.get(index);
            var loBin = this.bins.get(index - 1);
            if (Math.abs(this.shortestDistance(hiBin.center, normalized)) < Math.abs(this.shortestDistance(loBin.center, normalized))) {
              return hiBin;
            } else {
              return loBin;
            }
          }
          // Get the bin with the largest count.

        }, {
          key: "largestBin",
          value: function largestBin() {
            if (this.itemCount < 1) {
              return undefined;
            }
            return this.bins.reduce(function (a, b) {
              return a.count > b.count ? a : b;
            }, new Bin(0, -1));
          }
          // Get the bin with the smallest center.

        }, {
          key: "maxBin",
          value: function maxBin() {
            if (this.itemCount < 1) {
              return undefined;
            }
            return this.bins.get(-1);
          }
          // Get the bin with the largest center.

        }, {
          key: "minBin",
          value: function minBin() {
            if (this.itemCount < 1) {
              return undefined;
            }
            return this.bins.get(0);
          }
          // Estimate the (fractional) number of items between two angular end-points.

        }, {
          key: "countItems",
          value: function countItems() {
            var _this7 = this;

            var start = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 0;
            var stop = arguments[1];

            if (this.itemCount < 1) {
              return 0;
            }
            // (A variation on) Algorithm 3: Sum Procedure from Ben-Haim & Tom-Tov (2010) p 852
            // Algorithm input requires a histogram h (self), and two points b_i and b_z such that p_1 < b_i < b_z < p_B, and
            // returns the estimated number of points in the interval [b_i, b_z].
            var end = stop !== undefined ? stop : this.modulo;
            if (this.binCount < 2 || end - start === this.modulo) {
              return this.itemCount;
            }
            var lo = this.toRadians(start);
            var hi = this.toRadians(end);
            if (lo === hi) {
              return 0;
            }
            var count = this.bins.filter(function (b) {
              return _this7.isBetween(b.center, lo, hi, false);
            }).reduce(function (a, b) {
              return a + b.count;
            }, 0);
            if (this.itemCount <= this.maxBins) {
              return count;
            }
            // Lower count is the same as in the paper, but with s subtracted from mi / 2
            var bin = new Bin(lo); // Create 'fake' bin
            // Line 1: Find i such that p_i < b_i < p_{i+1}
            var index = this.bins.indexFor(bin);
            var hiBin = this.bins.get(index);
            var loBin = this.bins.get(index - 1);
            // Line 2: Set s = ((m_i + m_bi) / 2) * ((b − p_i) / (p_{i+1} − p_i))
            //         where m_bi = m_i + (m_{i+1} - m_i) / (p_{i+1} - p_i) * (b − p_i).
            // Check for special case where hi and lo are the same. Here we just return a fraction of the count.
            var pDiff = Math.abs(this.shortestDistance(hiBin.center, loBin.center));
            var bDiff = Math.abs(this.shortestDistance(lo, loBin.center));
            var mDiff = hiBin.count - loBin.count;
            var mb = loBin.count + mDiff / pDiff * bDiff;
            var s = (loBin.count + mb) / 2 * (bDiff / pDiff);
            count += loBin.count / 2 - s;
            bin = new Bin(hi, 1); // Create 'fake' bin
            index = this.bins.indexFor(bin);
            hiBin = this.bins.get(index);
            loBin = this.bins.get(index - 1);
            // Line 2: Set s = ((m_i + m_bi) / 2) * ((b − p_i) / (p_{i+1} − p_i))
            //         where m_bi = m_i + (m_{i+1} - m_i) / (p_{i+1} - p_i) * (b − p_i).
            // Check for special case where hi and lo are the same. Here we just return a fraction of the count.
            pDiff = Math.abs(this.shortestDistance(hiBin.center, loBin.center));
            bDiff = Math.abs(this.shortestDistance(hi, loBin.center));
            mDiff = hiBin.count - loBin.count;
            mb = loBin.count + mDiff / pDiff * bDiff;
            s = (loBin.count + mb) / 2 * (bDiff / pDiff);
            count += s - hiBin.count / 2;
            return count;
          }
          // Convert and normalize angular values into radians in [0, 2π)

        }, {
          key: "toRadians",
          value: function toRadians(angle) {
            var result = this.modulo === Unit.radians ? angle % this.modulo : angle % this.modulo / this.modulo * Unit.radians;
            // If negative angles, shift back into [0, 2π)
            return result < 0 ? result + Unit.radians : result;
          }
          // Convert radians into angular values in [0, modulo).

        }, {
          key: "fromRadians",
          value: function fromRadians(radian) {
            var result = this.modulo === Unit.radians ? radian % this.modulo : radian % Unit.radians / Unit.radians * this.modulo;
            // If negative angles, shift back into [0, modulo)
            return result < 0 ? result + this.modulo : result;
          }
        }, {
          key: "pushFrom",
          value: function pushFrom(items) {
            var _iteratorNormalCompletion6 = true;
            var _didIteratorError6 = false;
            var _iteratorError6 = undefined;

            try {
              for (var _iterator6 = items[Symbol.iterator](), _step6; !(_iteratorNormalCompletion6 = (_step6 = _iterator6.next()).done); _iteratorNormalCompletion6 = true) {
                var item = _step6.value;

                this.push(item, 1);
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

            return this;
          }
          // Insert a single data value into the histogram with the given count
          //
          // - Parameters:
          //   - item: The input angle.
          //   - count: The weight of the input item. This is 1 by default.

        }, {
          key: "push",
          value: function push(item) {
            var count = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 1;

            // Algorithm 1: Update Procedure from Ben-Haim & Tom-Tov (2010) p 851.
            // Algorithm input requires a histogram h (self), and a point p (item).
            // Unlike in the paper, we allow for (positive) integer counts.
            var normalized = item % this.modulo;
            var min = this.limits.min;
            var max = this.limits.max;
            this.limits.min = min !== undefined ? Math.min(min, normalized) : normalized;
            this.limits.max = max !== undefined ? Math.max(max, normalized) : normalized;
            normalized = this.toRadians(item); // _Now_ we convert to radians
            // Lines 1-3: If p = p_i for some i then m_i += 1
            //            We ignore this step in favor of automatically merging any zero distance bin pairs in a later step
            // Lines 4-5: Add the bin (p, 1) to the histogram, resulting in a histogram of B+1 bins h ∪ {(p, 1)}
            //            Sort the sequence p_1, ..., p_{B+1}. In our case, bins is a sorted array, so sorting is implicit.
            var bin = new Bin(normalized, count);
            if (!this.isAdaptive || this.bins.includes(bin)) {
              // Simply find the neatest bin and add this item's count/weight.
              var nearBin = this.nearestBin(item);
              if (nearBin !== undefined) {
                nearBin.count += count;
              }
            } else {
              this.bins.push(bin);
              // Lines 6-7: Find a point q_i that minimizes q_{i+1} - q_i. Replace the bins (q, ki), (qi+1, ki+1) with new bin.
              this.compressBins();
            }
            this.itemCount += count;
            return this;
          }
          // Merge/union histograms to produce a single output histogram.

        }, {
          key: "merge",
          value: function merge() {
            // Algorithm 2: Merge Procedure from Ben-Haim & Tom-Tov (2010) p 852.
            // Algorithm input requires two histograms (lhs and rhs) (h_1, h_2) with matching maxBins.
            // Lines 1-2: Add all bins from h_2 to h_1 and sort the sequence
            var max = this.limits.max;
            var min = this.limits.min;

            for (var _len5 = arguments.length, others = Array(_len5), _key5 = 0; _key5 < _len5; _key5++) {
              others[_key5] = arguments[_key5];
            }

            var _iteratorNormalCompletion7 = true;
            var _didIteratorError7 = false;
            var _iteratorError7 = undefined;

            try {
              for (var _iterator7 = others[Symbol.iterator](), _step7; !(_iteratorNormalCompletion7 = (_step7 = _iterator7.next()).done); _iteratorNormalCompletion7 = true) {
                var other = _step7.value;

                var array = Array.from(this.bins).concat(Array.from(other.bins));
                this.bins = new SortedArray_1.default(array, this.bins.compareFunction);
                this.itemCount += other.itemCount;
                if (other.limits.max !== undefined) {
                  max = max !== undefined ? Math.max(max, other.limits.max) : other.limits.max;
                }
                if (other.limits.min !== undefined) {
                  min = min !== undefined ? Math.min(min, other.limits.min) : other.limits.min;
                }
              }
              // Lines 3-6: Find a point q_i that minimizes q_i+1 − q_i.
              // Replace the bins (q_i, k_i), (q_i+1, k_i+1) by the bin:
              // (q_i*k_i + q_{i+1}*k_{i+1} / k_i + K_{i+1)}, k_i + k_{i+1})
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

            this.compressBins();
            this.limits = { min: min, max: max };
            // Return a histogram with B bins that represents the set S_1 ∪ S_2, where
            // S_1 and S_2 are the sets represented by h_1 and h_2, respectively.
            return this;
          }
        }, {
          key: "combineBins",
          value: function combineBins(index) {
            // Algorithm 1: Update Procedure from Ben-Haim & Tom-Tov (2010) p 851
            // Line 7: Replace bins...
            var a = this.bins.get(index); // (q_{i+1}, k_{i+1})
            var b = this.bins.get(index - 1); // (q_i, k_i)
            // ... by the bin (q_i*k_i + q_{i+1}*k_{i+1} / k_i + K_{i+1)}, k_i + k_{i+1}).
            var newBin = new Bin(0);
            newBin.sum = { sin: a.sum.sin + b.sum.sin, cos: a.sum.cos + b.sum.cos };
            newBin.count = a.count + b.count;
            return newBin;
          }
          // Reduce number of bins to maxBins, merging nearby bins are necessary.

        }, {
          key: "compressBins",
          value: function compressBins() {
            // Algorithm 1: Update Procedure from Ben-Haim & Tom-Tov (2010) p 851
            while (this.binCount > this.maxBins) {
              // Since binCount is greater than maxBins, we know we have at least 1 valid bin
              var maxDist = Infinity;
              var maxIndex = 0;
              // Line 6: Find a point q_i that minimizes q_{i+1} - q_i.
              for (var upperIndex = 0; upperIndex < this.bins.length; upperIndex++) {
                var currentDist = Math.abs(this.shortestDistance(this.bins.get(upperIndex).center, this.bins.get(upperIndex - 1).center));
                if (currentDist < maxDist) {
                  maxDist = currentDist;
                  maxIndex = upperIndex;
                }
              }
              // Line 7: Replace the bins (q_i, k_i), (q_{i+1}, k_{i+1}) by the bin:
              //         (q_i*k_i + q_{i+1}*k_{i+1} / k_i + K_{i+1)}, k_i + k_{i+1}).
              var newBin = this.combineBins(maxIndex);
              this.bins.set(maxIndex - 1, newBin);
              this.bins.remove(maxIndex);
            }
            return;
          }
          // Normalize an arbitrary angle to the interval [-modulo / 2, modulo / 2)

        }, {
          key: "normalizeHalf",
          value: function normalizeHalf(angle) {
            var halfScale = this.modulo / 2;
            var result = (angle + halfScale) % this.modulo - halfScale;
            return result < 0 ? result + this.modulo : result;
          }
        }, {
          key: "binCount",
          get: function get() {
            return this.bins.length;
          }
          // Get whether the histogram has any bins.

        }, {
          key: "isEmpty",
          get: function get() {
            return this.bins.length < 1;
          }
        }]);

        return CircularHistogram;
      }();

      exports.CircularHistogram = CircularHistogram;
      (function (CircularHistogram) {
        var Bin = function () {
          // Main constructor.
          function Bin(center) {
            var count = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 1;

            _classCallCheck(this, Bin);

            // Total count of items contains within the bin.
            this.count = 0;
            // Internal quantities needed to tracking center and kappa.
            this.sum = { sin: 0, cos: 0 };
            this.sum = { sin: Math.sin(center), cos: Math.cos(center) };
            this.count = count;
          }
          // Mean center of the bin.


          _createClass(Bin, [{
            key: "center",
            get: function get() {
              var mean = Math.atan2(this.sum.sin, this.sum.cos);
              return mean < 0 ? mean + Unit.radians : mean;
            }
            // Maximum likelihood estimate of the kappa concentration parameter of the bin.

          }, {
            key: "spread",
            get: function get() {
              var length = Math.sqrt(Math.pow(this.sum.sin, 2) + Math.pow(this.sum.cos, 2)) / this.count;
              return utils_1.Bessel.inverseRatio(length) || 0;
            }
          }]);

          return Bin;
        }();

        CircularHistogram.Bin = Bin;
        var Unit = void 0;
        (function (Unit) {
          Unit[Unit["radians"] = 2 * Math.PI] = "radians";
          Unit[Unit["degrees"] = 360] = "degrees";
          Unit[Unit["secondsOfDay"] = 86400] = "secondsOfDay";
          Unit[Unit["minutesOfDay"] = 1440] = "minutesOfDay";
          Unit[Unit["hoursOfDay"] = 24] = "hoursOfDay";
          Unit[Unit["daysOfWeek"] = 7] = "daysOfWeek";
          Unit[Unit["daysOfYear"] = 365] = "daysOfYear";
          Unit[Unit["monthsOfYear"] = 12] = "monthsOfYear";
        })(Unit = CircularHistogram.Unit || (CircularHistogram.Unit = {}));
      })(CircularHistogram = exports.CircularHistogram || (exports.CircularHistogram = {}));
      var Bin = CircularHistogram.Bin;
      var Unit = CircularHistogram.Unit;
    }, { "./SortedArray": 28, "./utils": 29 }], 27: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var SortedArray_1 = require("./SortedArray");
      var utils_1 = require("./utils");

      var LinearHistogram = function () {
        // Main constructor
        function LinearHistogram() {
          var _this8 = this;

          var maxBins = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 64;
          var bins = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : [];

          _classCallCheck(this, LinearHistogram);

          // The maximum number of bins to use to approximate the data distribution
          this.maxBins = 64;
          // Whether this is a weighted histogram. TODO: Not currently used.
          this.isWeighted = false;
          // Whether or not the histogram bins are allowed to dynamically adjust to the data.
          this.isAdaptive = true;
          // The total count/number of inserts. h_c = ∑_{i=1}^B m_i) (using notation from paper)
          this.itemCount = 0;
          // The observed range of the underlying distribution [min, max]
          this.limits = { min: undefined, max: undefined };
          this.maxBins = maxBins;
          this.bins = new SortedArray_1.default(bins, function (a, b) {
            return a.center < b.center ? -1 : a.center > b.center ? 1 : 0;
          });
          // Initialize properties external to bins with bin values/info
          this.bins.forEach(function (b) {
            _this8.itemCount += b.count;
            _this8.limits.min = _this8.limits.min !== undefined ? Math.min(_this8.limits.min, b.center) : b.center;
            _this8.limits.max = _this8.limits.max !== undefined ? Math.max(_this8.limits.max, b.center) : b.center;
          });
        }
        // Compute the (possibly weighted) difference between two bin means.
        // - Parameters:
        //   - a A histogram bin.
        //   - b A histogram bin.
        //   - weighted Whether to use gap weighting when comparing means.
        // - Returns: The (possibly weighted) difference between bin means.


        _createClass(LinearHistogram, [{
          key: "reset",

          // Reset the histogram values and bins.
          value: function reset() {
            this.itemCount = 0;
            var compareFunction = this.bins.compareFunction;
            this.bins = new SortedArray_1.default();
            this.bins.compareFunction = compareFunction;
            this.limits = { min: NaN, max: NaN };
          }
          // Get the min observed value.

        }, {
          key: "min",
          value: function min() {
            return this.limits.min;
          }
          // Get the max observed value.

        }, {
          key: "max",
          value: function max() {
            return this.limits.max;
          }
          // Get the approximate mean.

        }, {
          key: "mean",
          value: function mean() {
            if (this.itemCount < 1) {
              return undefined;
            }
            return this.bins.reduce(function (a, b) {
              return a + b.sum;
            }, 0) / this.itemCount;
          }
          // Get approximate variance.

        }, {
          key: "variance",
          value: function variance() {
            if (this.itemCount < 2) {
              return undefined;
            }
            // TODO: We _could_ do this in one pass... but this is easier
            var mean = this.mean();
            if (mean !== undefined) {
              return this.bins.reduce(function (total, b) {
                return Math.pow(b.center - mean, 2) * b.count + total;
              }, 0) / this.itemCount;
            }
            return undefined;
          }
          // Get approximate standard deviation.

        }, {
          key: "standardDeviation",
          value: function standardDeviation() {
            var variance = this.variance();
            return variance !== undefined ? Math.sqrt(variance) : undefined;
          }
          // Evaluate the approximated empirical probability density function at a given value.
          // - Description:
          //   We assume that our underlying density function can be approximated using a Gaussian mixture model. A Gaussian
          //   mixture model is parameterized by two types of values, the mixture _component weights_ and the component _means_
          //   and _variances/covariances_. For a Gaussian mixture model with K components, the kth component has a mean of
          //   μ_k and variance of σ^2_k for the univariate case and a mean of Μ_k and covariance matrix of Σ_k for the
          //   multivariate case. The mixture component weights are defined as Φ_k for component C_k, with the constraint that
          //   Σ_{i=1}^K Φ_i = 1 so that the total probability distribution normalizes to 1. If the component weights aren't
          //   learned, they can be viewed as an a-priori distribution over components such that P(x generated by C_k) = Φ_k.
          //   If they are instead learned (as in our case), they are the a-posteriori estimates of the component probabilities
          //   given the data. Our one dimensional model is of the form (in LaTeX notation):
          //   \begin{align}
          //                                   p(x) &= \sum_{i=1}^K\phi_i \mathcal{N}(x \;|\; \mu_i, \sigma_i)\\
          //   \mathcal{N}(x \;|\; \mu_i, \sigma_i) &= \frac{1}{\sigma_i\sqrt{2\pi}} \exp(-\frac{(x-\mu_i)^2}{2\sigma_i^2})\\
          //                     \sum_{i=1}^K\phi_i &= 1
          //   \end{align}
          //   Since we have learned the means, variances, and counts (weights) of multiple bins that approximate the
          //   underlying distribution, we effectively have all we need to compute our mixture model. Then, for a given input
          //   `value`, we simply take the sum of the Gaussian density estimates for that value at each bin mean (`center`),
          //    using the bin's variance estimate (`spread`), weighted by the bin's `count`.
          // - Reference: https://brilliant.org/wiki/gaussian-mixture-model/

        }, {
          key: "density",
          value: function density(value) {
            var _this9 = this;

            // For itemCount < maxBins, we treat this as a discrete (rather than continuous) distribution, returning the
            // probability _mass_ function, rather than _density_ function.
            if (this.itemCount <= this.maxBins) {
              var nearest = this.nearestBin(value);
              if (nearest && Math.abs(LinearHistogram.diffBins(nearest, new Bin(value))) < 1e-5) {
                return nearest.count / this.itemCount;
              } else {
                return 0.0;
              }
            }
            return this.bins.filter(function (a) {
              return a.count > 1 || a.center === value;
            }).map(function (b) {
              return b.count / _this9.itemCount * utils_1.gaussianDensity(value, b.center, Math.sqrt(b.spread));
            }).reduce(function (a, b) {
              return a + b;
            });
          }
          // Get the bin closest to a given input angle.

        }, {
          key: "nearestBin",
          value: function nearestBin(value) {
            if (this.binCount < 1) {
              return undefined;
            }
            var bin = new Bin(value);
            var index = this.bins.indexFor(bin);
            var hiBin = this.bins.get(index);
            if (index === 0) {
              return hiBin;
            }
            var loBin = this.bins.get(index - 1);
            if (index === this.bins.length) {
              return loBin;
            }
            if (Math.abs(LinearHistogram.diffBins(hiBin, bin)) < Math.abs(LinearHistogram.diffBins(loBin, bin))) {
              return hiBin;
            } else {
              return loBin;
            }
          }
          // Get the bin with the largest count.

        }, {
          key: "largestBin",
          value: function largestBin() {
            if (this.itemCount < 1) {
              return undefined;
            }
            return this.bins.reduce(function (a, b) {
              return a.count > b.count ? a : b;
            }, new Bin(0, -1));
          }
          // Get the bin with the smallest center.

        }, {
          key: "maxBin",
          value: function maxBin() {
            if (this.itemCount < 1) {
              return undefined;
            }
            return this.bins.get(-1);
          }
          // Get the bin with the largest center.

        }, {
          key: "minBin",
          value: function minBin() {
            if (this.itemCount < 1) {
              return undefined;
            }
            return this.bins.get(0);
          }
          // Estimate the (fractional) number of items between two angular end-points.

        }, {
          key: "countItems",
          value: function countItems(start, stop) {
            if (this.itemCount < 1) {
              return 0;
            }
            // (A variation on) Algorithm 3: Sum Procedure from Ben-Haim & Tom-Tov (2010) p 852
            // Algorithm input requires a histogram h (self), and two points b_i and b_z such that p_1 < b_i < b_z < p_B, and
            // returns the estimated number of points in the interval [b_i, b_z].
            var max = this.max();
            var end = stop !== undefined ? stop : max !== undefined ? max : start;
            var lower = start < end ? start : end;
            var upper = end > lower ? end : start;
            if (this.binCount < 2) {
              return this.itemCount;
            }
            return this.cumulativeCount(upper) - this.cumulativeCount(lower);
          }
        }, {
          key: "cumulativeCount",
          value: function cumulativeCount(stop) {
            if (this.itemCount < 1) {
              return 0;
            }
            // (A variation on) Algorithm 3: Sum Procedure from Ben-Haim & Tom-Tov (2010) p 852
            // Algorithm input requires a histogram h (self), and a point b such that p < b < p_B, and
            // returns the estimated number of points in the interval (-∞, b].
            // Short-circuit for basic queries
            var max = this.max();
            var min = this.min();
            if (stop >= (max !== undefined ? max : -Infinity)) {
              return this.itemCount;
            } else if (stop <= (min !== undefined ? min : +Infinity)) {
              return 0;
            }
            // Steps 3-6: s = ∑_{j=i-1}^0 m_j + m_i/2
            var count = this.bins.filter(function (b) {
              return b.center <= stop;
            }).reduce(function (a, b) {
              return a + b.count;
            }, 0);
            if (this.itemCount <= this.maxBins) {
              return count;
            }
            // Step 1: Find i such that p_i < b < p_{i+1}
            var bin = new Bin(stop); // Create 'fake' bin
            var index = this.bins.indexFor(bin);
            var hiBin = index === this.bins.length ? this.bins.get(index - 1) : this.bins.get(index);
            if (hiBin.center === stop) {
              return count;
            }
            var loBin = index === 0 ? this.bins.get(index) : this.bins.get(index - 1);
            // Step 2: Set s = ((m_i + m_b) / 2) * ((b − p_i) / (p_{i+1} − p_i))
            // where m_b = m_i + (m_{i+1} - m_i) / (p_{i+1} - p_i) * (b − p_i).
            var pDiff = hiBin.center - loBin.center;
            var bDiff = stop - loBin.center;
            // TODO: I don't think this is possible given how we compute the index
            // if (bDiff === 0) {
            //   return count - loBin.count / 2
            // }
            var mDiff = hiBin.count - loBin.count;
            var mb = loBin.count + mDiff / pDiff * bDiff;
            var s = loBin === this.minBin() ? loBin.count / 2 : count - loBin.count;
            return s + (loBin.count + mb) / 2 * (bDiff / pDiff);
          }
        }, {
          key: "pushFrom",
          value: function pushFrom(items) {
            var _iteratorNormalCompletion8 = true;
            var _didIteratorError8 = false;
            var _iteratorError8 = undefined;

            try {
              for (var _iterator8 = items[Symbol.iterator](), _step8; !(_iteratorNormalCompletion8 = (_step8 = _iterator8.next()).done); _iteratorNormalCompletion8 = true) {
                var item = _step8.value;

                this.push(item, 1);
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

            return this;
          }
          // Insert a single data value into the histogram with the given count
          //
          // - Parameters:
          //   - item: The input angle.
          //   - count: The weight of the input item. This is 1 by default.

        }, {
          key: "push",
          value: function push(item) {
            var count = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 1;

            // Algorithm 1: Update Procedure from Ben-Haim & Tom-Tov (2010) p 851.
            // Algorithm input requires a histogram h (self), and a point p (item).
            // Unlike in the paper, we allow for (positive) integer counts.
            var min = this.limits.min;
            var max = this.limits.max;
            this.limits.min = min !== undefined ? Math.min(min, item) : item;
            this.limits.max = max !== undefined ? Math.max(max, item) : item;
            // Lines 1-3: If p = p_i for some i then m_i += 1
            //            We ignore this step in favor of automatically merging any zero distance bin pairs in a later step
            // Lines 4-5: Add the bin (p, 1) to the histogram, resulting in a histogram of B+1 bins h ∪ {(p, 1)}
            //            Sort the sequence p_1, ..., p_{B+1}. In our case, bins is a sorted array, so sorting is implicit.
            var bin = new Bin(item, count);
            if (!this.isAdaptive || this.bins.includes(bin)) {
              // Simply find the neatest bin and add this item's count/weight.
              var nearBin = this.nearestBin(item);
              if (nearBin !== undefined) {
                nearBin.count += count;
                nearBin.sum += item;
              }
            } else {
              this.bins.push(bin);
              // Lines 6-7: Find a point q_i that minimizes q_{i+1} - q_i. Replace the bins (q, ki), (qi+1, ki+1) with new bin.
              this.compressBins();
            }
            this.itemCount += count;
            return this;
          }
          // Merge/union histograms to produce a single output histogram.

        }, {
          key: "merge",
          value: function merge() {
            // Algorithm 2: Merge Procedure from Ben-Haim & Tom-Tov (2010) p 852.
            // Algorithm input requires two histograms (lhs and rhs) (h_1, h_2) with matching maxBins.
            // Lines 1-2: Add all bins from h_2 to h_1 and sort the sequence
            var max = this.limits.max;
            var min = this.limits.min;

            for (var _len6 = arguments.length, others = Array(_len6), _key6 = 0; _key6 < _len6; _key6++) {
              others[_key6] = arguments[_key6];
            }

            var _iteratorNormalCompletion9 = true;
            var _didIteratorError9 = false;
            var _iteratorError9 = undefined;

            try {
              for (var _iterator9 = others[Symbol.iterator](), _step9; !(_iteratorNormalCompletion9 = (_step9 = _iterator9.next()).done); _iteratorNormalCompletion9 = true) {
                var other = _step9.value;

                var array = Array.from(this.bins).concat(Array.from(other.bins));
                this.bins = new SortedArray_1.default(array, this.bins.compareFunction);
                this.itemCount += other.itemCount;
                if (other.limits.max !== undefined) {
                  max = max !== undefined ? Math.max(max, other.limits.max) : other.limits.max;
                }
                if (other.limits.min !== undefined) {
                  min = min !== undefined ? Math.min(min, other.limits.min) : other.limits.min;
                }
              }
              // Lines 3-6: Find a point q_i that minimizes q_i+1 − q_i.
              // Replace the bins (q_i, k_i), (q_i+1, k_i+1) by the bin:
              // (q_i*k_i + q_{i+1}*k_{i+1} / k_i + K_{i+1)}, k_i + k_{i+1})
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

            this.compressBins();
            this.limits = { min: min, max: max };
            // Return a histogram with B bins that represents the set S_1 ∪ S_2, where
            // S_1 and S_2 are the sets represented by h_1 and h_2, respectively.
            return this;
          }
          // Reduce number of bins to maxBins, merging nearby bins are necessary.

        }, {
          key: "compressBins",
          value: function compressBins() {
            // Algorithm 1: Update Procedure from Ben-Haim & Tom-Tov (2010) p 851
            while (this.binCount > this.maxBins) {
              // Since binCount is greater than maxBins, we know we have at least 1 valid bin
              var maxDist = Infinity;
              var maxIndex = 0;
              var iterator = this.bins.entries();
              var lower = iterator.next().value;
              // Line 6: Find a point q_i that minimizes q_{i+1} - q_i.
              var _iteratorNormalCompletion10 = true;
              var _didIteratorError10 = false;
              var _iteratorError10 = undefined;

              try {
                for (var _iterator10 = iterator[Symbol.iterator](), _step10; !(_iteratorNormalCompletion10 = (_step10 = _iterator10.next()).done); _iteratorNormalCompletion10 = true) {
                  var upper = _step10.value;

                  var currentDist = Math.abs(LinearHistogram.diffBins(upper[1], lower[1], this.isWeighted));
                  if (currentDist < maxDist) {
                    maxDist = currentDist;
                    maxIndex = upper[0];
                  }
                  lower = upper;
                }
                // Line 7: Replace the bins (q_i, k_i), (q_{i+1}, k_{i+1}) by the bin:
                //         (q_i*k_i + q_{i+1}*k_{i+1} / k_i + K_{i+1)}, k_i + k_{i+1}).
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

              var newBin = LinearHistogram.combineBins(this.bins.get(maxIndex), this.bins.get(maxIndex - 1));
              // Careful with order of operations here, we _have_ to remove the higher bin first
              this.bins.set(maxIndex - 1, newBin);
              this.bins.remove(maxIndex);
            }
            return;
          }
        }, {
          key: "binCount",

          // Get the number of bins.
          get: function get() {
            return this.bins.length;
          }
          // Get whether the histogram has any bins.

        }, {
          key: "isEmpty",
          get: function get() {
            return this.bins.length < 1;
          }
        }], [{
          key: "diffBins",
          value: function diffBins(a, b) {
            var useWeight = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : false;

            // Part of Step 6 in Algorithm 1 from Ben-Haim & Tom-Tov (2010) p. 851
            var diff = Math.pow(b.center - a.center, 2);
            if (useWeight) {
              diff *= Math.log(Math.E + Math.min(a.count, b.count));
            }
            return diff;
          }
        }, {
          key: "combineBins",
          value: function combineBins(a, b) {
            // Algorithm 1: Update Procedure from Ben-Haim & Tom-Tov (2010) p 851
            // Line 7: Replace bins...
            var newBin = new Bin();
            newBin.sum = a.sum + b.sum;
            newBin.count = a.count + b.count;
            // ... by the bin (q_i*k_i + q_{i+1}*k_{i+1} / k_i + K_{i+1)}, k_i + k_{i+1}).
            var variance = Math.pow(a.center - b.center, 2) * a.count * b.count / newBin.count;
            newBin.spread = a.spread + b.spread + variance;
            return newBin;
          }
        }]);

        return LinearHistogram;
      }();

      exports.LinearHistogram = LinearHistogram;
      (function (LinearHistogram) {
        var Bin = function () {
          // Main constructor.
          function Bin() {
            var center = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : NaN;
            var count = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 1;

            _classCallCheck(this, Bin);

            // The total sum of squared deviations from the mean.
            // This is essentially a recursive residual metric, and is not _really_ an approximation.
            this.spread = 0;
            // Total count of items contains within the bin.
            this.count = 0;
            // Internal sum needed for tracking center and sigma.
            this.sum = 0;
            this.sum = center * count;
            this.count = count;
          }
          // Mean center of the bin.


          _createClass(Bin, [{
            key: "center",
            get: function get() {
              return this.sum / this.count;
            }
          }]);

          return Bin;
        }();

        LinearHistogram.Bin = Bin;
      })(LinearHistogram = exports.LinearHistogram || (exports.LinearHistogram = {}));
      var Bin = LinearHistogram.Bin;
    }, { "./SortedArray": 28, "./utils": 29 }], 28: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });

      var SortedArray = function () {
        function SortedArray() {
          var array = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : [];
          var compareFunction = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : SortedArray.defaultCompare;
          var sorted = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : false;

          _classCallCheck(this, SortedArray);

          this.compareFunction = SortedArray.defaultCompare;
          this.data = array;
          if (!sorted) {
            this.data.sort(compareFunction);
          }
          this.compareFunction = compareFunction;
        }

        _createClass(SortedArray, [{
          key: "get",
          value: function get(index) {
            return this.data[this.wrapIndex(index)];
          }
        }, {
          key: "set",
          value: function set(index, value) {
            this.data[this.wrapIndex(index)] = value;
          }
          // public slice(begin?: number, end?: number): SortedArray<T> {
          //   return new SortedArray(this.data.slice(begin ? begin : 0, end ? end : this.data.length), this.compareFunction)
          // }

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
          // public values(): IterableIterator<T> {
          //   return this.data.values()
          // }
          //
          // public keys(): IterableIterator<number> {
          //   return this.data.keys()
          // }

        }, {
          key: "reduce",
          value: function reduce(callback, initialValue) {
            if (initialValue !== undefined) {
              return this.data.reduce(callback, initialValue);
            } else {
              return this.data.reduce(callback);
            }
          }
        }, {
          key: "map",
          value: function map(callback, thisArg) {
            return this.data.map(callback, thisArg);
          }
        }, {
          key: "forEach",
          value: function forEach(callback, thisArg) {
            return this.data.forEach(callback, thisArg);
          }
        }, {
          key: "filter",
          value: function filter(callback, thisArg) {
            return new SortedArray(this.data.filter(callback, thisArg), this.compareFunction, true);
          }
        }, {
          key: "remove",
          value: function remove(index) {
            var result = this.data.splice(index, 1);
            this.data.sort(this.compareFunction);
            return result[0];
          }
        }, {
          key: "indexFor",
          value: function indexFor(item) {
            if (this.length < 1) {
              return this.length;
            }
            var left = 0;
            var right = this.length - 1;
            while (left <= right) {
              var mid = left + Math.floor((right - left) / 2);
              var candidate = this.data[mid];
              var c = this.compareFunction(candidate, item);
              if (c < 0) {
                left = mid + 1;
              } else if (c > 0) {
                right = mid - 1;
              } else {
                return mid;
              }
            }
            return left; // Not found, return insertion index
          }
        }, {
          key: "push",
          value: function push(item) {
            var top = this.data.push(item) - 1;
            while (top) {
              if (this.compareFunction(item, this.data[top - 1]) > 0) {
                break;
              }
              this.data[top] = this.data[top - 1];
              this.data[top - 1] = item;
              top--;
            }
            return this.length;
          }
        }, {
          key: "includes",
          value: function includes(searchElement) {
            return this.equalTo(searchElement) > -1;
          }
        }, {
          key: "equalTo",
          value: function equalTo(item) {
            var i = this.indexFor(item);
            if (this.data[i]) {
              return this.compareFunction(this.data[i], item) === 0 ? i : -1;
            }
            return -1;
          }
        }, {
          key: "wrapIndex",
          value: function wrapIndex(index) {
            var wrap = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : true;

            if (wrap) {
              if (index < 0) {
                return this.wrapIndex(this.length + index, true);
              } else if (index >= this.length && this.length !== 0) {
                return this.wrapIndex(index - this.length, true);
              }
            }
            return index;
          }
        }, {
          key: "length",
          get: function get() {
            return this.data.length;
          }
        }], [{
          key: "defaultCompare",
          value: function defaultCompare(a, b) {
            return a < b ? -1 : a > b ? 1 : 0;
          }
        }]);

        return SortedArray;
      }();

      exports.default = SortedArray;
    }, {}], 29: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      // A namespace with lower level functions for computing Bessel functions
      var Bessel;
      (function (Bessel) {
        // Modified Bessel function (I_0(x)) of the first kind of order 0
        function I0(x) {
          var exponential = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : true;

          // The Bessel methods here use an approximating polynomial and evaluate it using Horner's method
          function horner(array, value) {
            return array.reduce(function (a, b) {
              return value * a + b;
            });
          }
          var b0_a = [1.0, 3.5156229, 3.0899424, 1.2067492, 0.2659732, 0.360768e-1, 0.45813e-2].reverse();
          var b0_b = [0.39894228, 0.1328592e-1, 0.225319e-2, -0.157565e-2, 0.916281e-2, -0.2057706e-1, 0.2635537e-1, -0.1647633e-1, 0.392377e-2].reverse();
          if (x <= 3.75) {
            return (exponential ? Math.exp(-x) : 1.0) * horner(b0_a, x * x / (3.75 * 3.75));
          } else if (x >= 710) {
            return 1.0 / Math.sqrt(2.0 * Math.PI * x);
          } else {
            var value = Math.exp(Math.abs(x)) / Math.sqrt(Math.abs(x)) * horner(b0_b, 3.75 / Math.abs(x));
            return (exponential ? Math.exp(-x) : 1.0) * value;
          }
        }
        Bessel.I0 = I0;
        // Inverse function of the ratio of the first and zeroth order Bessel functions of the first kind.
        // Used to compute approximation to ML estimate of concentration parameter (kappa) of von Mises distribution.
        // TODO: Replace with version with more liberal license?
        function inverseRatio(x) {
          if (x === undefined) {
            return x;
          }
          if (x < 0 || x > 1) {
            throw Error("x must be in the interval between 0 and 1.");
          }
          if (x < 0.53) {
            return 2.0 * x + Math.pow(x, 3) + 5.0 * Math.pow(x, 5) / 6.0;
          } else if (x < 0.85) {
            return -0.4 + 1.39 * x + 0.43 / (1.0 - x);
          } else {
            return 1.0 / (Math.pow(x, 3) - 4.0 * Math.pow(x, 2) + 3.0 * x);
          }
        }
        Bessel.inverseRatio = inverseRatio;
      })(Bessel = exports.Bessel || (exports.Bessel = {}));
      function vonMisesDensity(x, mu, kappa) {
        var scale = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : 1.0;

        if (kappa === 0) {
          return scale / (2 * Math.PI);
        } else if (kappa < 1e5) {
          return scale / (2.0 * Math.PI * Bessel.I0(kappa, true)) * Math.pow(Math.exp(Math.cos(x - mu) - 1), kappa);
        }
        return (x - mu) % (2.0 * Math.PI) === 0 ? Infinity : 0;
      }
      exports.vonMisesDensity = vonMisesDensity;
      function gaussianDensity(x, mu, sigma) {
        if (2 * sigma === 0) {
          return Infinity;
        }
        var exponent = -Math.pow(x - mu, 2) / (2 * sigma);
        var raised = Math.exp(exponent);
        var reciprocal = 1 / Math.sqrt(2 * Math.PI * sigma);
        return reciprocal * raised;
      }
      exports.gaussianDensity = gaussianDensity;
      // export function welchTest(a: HistogramBin, b: HistogramBin): {stat: number, prob: number} {
      //   const t = (a.center - b.center) / Math.sqrt((a.spread / a.count) + (b.spread / b.count))
      //   const lhs = Math.pow(a.spread, 2) / (Math.pow(a.count, 2) * (a.count - 1))
      //   const rhs = Math.pow(b.spread, 2) / (Math.pow(b.count, 2) * (b.count - 1))
      //   const nu = Math.pow((a.spread / a.count) + (b.spread / b.count), 2) / (lhs + rhs)
      //
      //   return {stat: t, prob: _subtprob(nu, Math.abs(t)) * 2}
      //
      // }
      //
      // function _subtprob($n: number, $x: number): number {
      //   let $a: number
      //   let $b: number
      //   const $w = Math.atan2($x / Math.sqrt($n), 1)
      //   const $z = Math.pow(Math.cos($w), 2)
      //   let $y = 1
      //   for (let $i = $n - 2; $i >= 2; $i -= 2) {
      //     $y = 1 + ($i - 1) / $i * $z * $y
      //   }
      //   if ($n % 2 === 0) {
      //     $a = Math.sin($w) / 2
      //     $b = 0.5
      //   } else {
      //     $a = ($n === 1) ? 0 : Math.sin($w) * Math.cos($w) / Math.PI
      //     $b = 0.5 + $w / Math.PI
      //   }
      //   return Math.max(0, 1 - $b - $a * $y)
      // }
    }, {}], 30: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var Cycle_1 = require("./src/Cycle");
      exports.Cycle = Cycle_1.Cycle;
      var Cycles = require("./src/Cycles");
      exports.Cycles = Cycles;
    }, { "./src/Cycle": 31, "./src/Cycles": 32 }], 31: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var uuid = require("uuid");
      var luxon_1 = require("luxon");
      var CycleAdditionStatus;
      (function (CycleAdditionStatus) {
        CycleAdditionStatus[CycleAdditionStatus["success"] = 0] = "success";
        CycleAdditionStatus[CycleAdditionStatus["broken"] = 1] = "broken";
        CycleAdditionStatus[CycleAdditionStatus["complete"] = 2] = "complete";
      })(CycleAdditionStatus = exports.CycleAdditionStatus || (exports.CycleAdditionStatus = {}));
      var Cycle = /** @class */function () {
        function Cycle(state, timestamp, initialAssociation) {
          this.initialAssociation = initialAssociation;
          this.id = uuid();
          this.observations = 1;
          this.ends = [];
          this.starts = [];
          this.states = [state];
          this.timestamp = timestamp;
          this.hash = this.getHash();
        }
        Cycle.prototype.addState = function (from, to, fromEnd, toStart) {
          if (this.finalState() === from) {
            var endOffset = this.ends.length === 0 ? 0 : this.ends[this.ends.length - 1];
            this.ends.push(this.getEpoch(fromEnd) - (this.getEpoch(this.timestamp) + endOffset));
            var startOffset = this.starts.length === 0 ? 0 : this.starts[this.starts.length - 1];
            this.starts.push(this.getEpoch(toStart) - (this.getEpoch(this.timestamp) + startOffset));
            this.states.push(to);
            if (this.complete()) {
              this.hash = this.getHash();
              return CycleAdditionStatus.complete;
            } else {
              return CycleAdditionStatus.success;
            }
          } else {
            return CycleAdditionStatus.broken;
          }
        };
        Cycle.prototype.contains = function (state) {
          return this.states.indexOf(state) > -1 || this.initialAssociation === state;
        };
        Cycle.prototype.complete = function () {
          return this.states.length > 0 && this.initialAssociation !== undefined && this.states[this.states.length - 1] === this.initialAssociation;
        };
        Cycle.prototype.clone = function () {
          var c = new Cycle(this.states[0], this.timestamp, this.initialAssociation);
          c.id = this.id;
          c.observations = this.observations;
          c.ends = [];
          for (var i = 0; i < this.ends.length; i++) {
            c.ends[i] = this.ends[i];
          }
          c.starts = [];
          for (var i = 0; i < this.starts.length; i++) {
            c.starts[i] = this.starts[i];
          }
          c.states = [];
          for (var i = 0; i < this.states.length; i++) {
            c.states[i] = this.states[i];
          }
          c.timestamp = this.timestamp;
          c.hash = this.hash;
          return c;
        };
        Cycle.prototype.finalState = function () {
          if (this.states.length > 0) {
            return this.states[this.states.length - 1];
          }
        };
        Cycle.prototype.merge = function (parent, child) {
          var indicies = this.states.map(function (s, idx) {
            if (s === child) {
              return idx;
            } else {
              return -1;
            }
          }).filter(function (s) {
            return s > -1;
          }) // only child matches
          .sort(function (a, b) {
            return b - a;
          }); // ascending order
          for (var _i = 0, indicies_1 = indicies; _i < indicies_1.length; _i++) {
            var i = indicies_1[_i];
            this.states[i] = parent;
          }
          if (indicies.length > 0) {
            this.deduplicate();
          }
          if (parent === this.initialAssociation || child === this.initialAssociation) {
            this.initialAssociation = parent;
            var returned = void 0;
            for (var i = 1; i < this.states.length - 1; i++) {
              if (this.states[i] === this.initialAssociation) {
                returned = i;
                break;
              }
            }
            if (returned !== undefined) {
              this.states.length = returned + 1;
              this.ends.length = returned;
              this.starts.length = returned;
            }
          }
          this.hash = this.getHash();
          if (this.complete() === true && this.states.length <= 2 || this.complete() === false && this.states.length <= 1) {
            return CycleAdditionStatus.broken;
          }
          if (this.complete()) {
            return CycleAdditionStatus.complete;
          }
          return CycleAdditionStatus.success;
        };
        Cycle.prototype.remove = function (association) {
          var indicies = this.states.map(function (s, idx) {
            if (s === association) {
              return idx;
            } else {
              return -1;
            }
          }).filter(function (s) {
            return s > -1;
          }) // only matches
          .sort(function (a, b) {
            return b - a;
          }); // ascending order
          if (indicies.length > 0) {
            for (var _i = 0, indicies_2 = indicies; _i < indicies_2.length; _i++) {
              var i = indicies_2[_i];
              this.states.splice(i, 1);
              this.ends.splice(i, 1);
              this.starts.splice(i - 1, 1);
            }
            this.deduplicate();
          }
          this.hash = this.getHash();
          if (association === this.initialAssociation || this.complete() === true && this.states.length <= 2 || this.complete() === false && this.states.length <= 1) {
            return CycleAdditionStatus.broken;
          } else if (this.complete()) {
            return CycleAdditionStatus.complete;
          }
          return CycleAdditionStatus.success;
        };
        /**
         * Returns the number of stops left from the from state to initialAssociation
         * @param {string} from
         * @returns {number[]}
         */
        Cycle.prototype.stopsLeft = function (from) {
          if (!this.contains(from)) {
            return;
          }
          if (this.states[0] === from) {
            return;
          }
          var positions = [];
          for (var i = 0; i < this.states.length; i++) {
            if (this.states[i] === from) {
              positions.push(this.states.length - i - 1);
            }
          }
          return positions;
        };
        /**
         * Returns the amount of time in the cycle after starting the from state
         * @param {string} from
         * @returns {number[]}
         */
        Cycle.prototype.timeAfter = function (from) {
          if (!this.contains(from)) {
            return;
          }
          if (this.states[0] === from) {
            return;
          }
          var final = this.starts[this.starts.length - 1];
          var remainders = [];
          for (var i = 0; i < this.states.length; i++) {
            if (this.states[i] === from) {
              remainders.push(final - this.starts[i]);
            }
          }
          return remainders;
        };
        Cycle.prototype.deduplicate = function () {
          var last;
          var indicies = this.states.map(function (s, idx) {
            if (s === last) {
              last = s;
              return idx;
            } else {
              last = s;
              return -1;
            }
          }).filter(function (s) {
            return s > -1;
          }) // only child matches
          .sort(function (a, b) {
            return b - a;
          }); // ascending order
          if (indicies.length > 0) {
            for (var _i = 0, indicies_3 = indicies; _i < indicies_3.length; _i++) {
              var i = indicies_3[_i];
              this.states.splice(i, 1);
              this.ends.splice(i, 1);
              this.starts.splice(i - 1, 1);
            }
          }
        };
        Cycle.prototype.getHash = function () {
          /* tslint:disable:no-bitwise*/
          var str = this.states.join("");
          var hash1 = (5381 << 16) + 5381;
          var hash2 = hash1;
          var hashPos = 0;
          while (hashPos < str.length) {
            hash1 = (hash1 << 5) + hash1 + (hash1 >> 27) ^ str.charCodeAt(hashPos);
            if (hashPos === str.length - 1) {
              break;
            }
            hash2 = (hash2 << 5) + hash2 + (hash2 >> 27) ^ str.charCodeAt(hashPos + 1);
            hashPos += 2;
          }
          return hash1 + hash2 * 1566083941;
          /* tslint:enable:no-bitwise*/
        };
        Cycle.prototype.getEpoch = function (iso) {
          return luxon_1.DateTime.fromISO(iso).valueOf();
        };
        return Cycle;
      }();
      exports.Cycle = Cycle;
    }, { "luxon": 22, "uuid": 71 }], 32: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var Cycle_1 = require("./Cycle");
      var luxon_1 = require("luxon");
      var Manager = /** @class */function () {
        function Manager(cycles, working) {
          this.cycles = cycles;
          this.working = working;
        }
        Manager.prototype.add = function (from, to, fromEnd, toStart) {
          if (this.working === undefined) {
            this.newWorkingCycle(from, to, fromEnd, toStart);
          } else {
            switch (this.working.addState(from, to, fromEnd, toStart)) {
              case Cycle_1.CycleAdditionStatus.broken:
                this.working = undefined;
                this.newWorkingCycle(from, to, fromEnd, toStart);
                break;
              case Cycle_1.CycleAdditionStatus.complete:
                // if we don't currently know the initialAssociation for Cycles, just keep the cycle as working
                if (this.initialAssociation === undefined) {
                  break;
                }
                // If our working cycle doesn't start for some reason at the initialAssociation, drop it.
                if (this.working.initialAssociation !== this.initialAssociation) {
                  this.working = undefined;
                  break;
                }
                var existing = this.get(this.working.hash);
                if (existing !== undefined) {
                  // TODO: emit new cycle increment event
                  existing.observations += 1;
                  existing.starts = this.working.starts.slice();
                  existing.ends = this.working.ends.slice();
                  existing.timestamp = this.working.timestamp;
                } else {
                  this.cycles.push(this.working.clone());
                }
                this.working = undefined;
                break;
              case Cycle_1.CycleAdditionStatus.success:
                break;
            }
          }
        };
        /**
         * Filters out any old cycles that are linked to a home other than the current home
         * @returns {Cycle[]}
         */
        Manager.prototype.getCurrentCycles = function () {
          var _this = this;
          return this.cycles.filter(function (c) {
            return c.initialAssociation === _this.initialAssociation;
          });
        };
        Manager.prototype.merge = function (parent, child) {
          // Find all cases where a cycle contains the child state
          var mergables = this.cycles.filter(function (c) {
            return c.contains(child);
          });
          for (var _i = 0, mergables_1 = mergables; _i < mergables_1.length; _i++) {
            var cycle = mergables_1[_i];
            // Merge the state in this cycle
            // If the Merge returns a broken cycle (e.g. a cycle with a single state), drop it
            if (cycle.merge(parent, child) === Cycle_1.CycleAdditionStatus.broken) {
              this.cycles.splice(this.cycles.indexOf(cycle), 1);
            }
          }
          if (this.working !== undefined && this.working.contains(child)) {
            // Merge the child state in our working cycle
            switch (this.working.merge(parent, child)) {
              // if the merge causes the cycle to be complete, store it of to .cycles
              case Cycle_1.CycleAdditionStatus.complete:
                this.cycles.push(this.working.clone());
                this.working = undefined;
                break;
              // if the merge causes it to be broken, (mostly single state cycle) drop it
              case Cycle_1.CycleAdditionStatus.broken:
                this.working = undefined;
                break;
            }
          }
          if (child === this.initialAssociation) {
            // no need to use the setInitialAssociation method here, since merges are handled above
            this.initialAssociation = parent;
          }
        };
        /**
         * Removes an association from any cycle that contains it.
         * May trigger removals and merges of Cycles
         * @param {string} association
         */
        Manager.prototype.remove = function (association) {
          // check main cycles
          var removable = this.cycles.filter(function (c) {
            return c.contains(association);
          });
          for (var _i = 0, removable_1 = removable; _i < removable_1.length; _i++) {
            var cycle = removable_1[_i];
            if (cycle.remove(association) === Cycle_1.CycleAdditionStatus.broken) {
              this.cycles.splice(this.cycles.indexOf(cycle), 1);
            }
          }
          if (this.working !== undefined && this.working.contains(association)) {
            // Merge the child state in our working cycle
            switch (this.working.remove(association)) {
              // if the merge causes the cycle to be complete, store it of to .cycles
              case Cycle_1.CycleAdditionStatus.complete:
                this.cycles.push(this.working.clone());
                this.working = undefined;
                break;
              // if the merge causes it to be broken, (mostly single state cycle) drop it
              case Cycle_1.CycleAdditionStatus.broken:
                this.working = undefined;
                break;
            }
          }
        };
        Manager.prototype.setInitialAssociation = function (state) {
          // update our global initial
          this.initialAssociation = state;
          // Update our working cycle
          if (this.working !== undefined && this.working.initialAssociation !== state) {
            // if we already have seen the initial state, let's shift the cycle up to that point
            if (this.working.states.indexOf(this.initialAssociation) < 0) {
              // just drop the old one
              this.working = undefined;
            } else {
              // copy the old object
              var workingCopy = this.working.clone();
              this.working = undefined;
              // just start building new cycles from our stored sequence of events.
              for (var i = 0; i < workingCopy.states.length - 1; i++) {
                // There is always one less start,end than there are states.
                var from = workingCopy.states[i];
                var to = workingCopy.states[i + 1];
                var newStart = workingCopy.getEpoch(workingCopy.timestamp) + workingCopy.starts[i];
                var start = luxon_1.DateTime.fromMillis(newStart).toISO();
                var newEnd = workingCopy.getEpoch(workingCopy.timestamp) + workingCopy.ends[i];
                var end = luxon_1.DateTime.fromMillis(newEnd).toISO();
                this.add(from, to, end, start);
              }
            }
          }
        };
        Manager.prototype.get = function (byHash) {
          return this.cycles.filter(function (c) {
            return c.hash === byHash;
          })[0];
        };
        Manager.prototype.newWorkingCycle = function (from, to, fromEnd, toStart) {
          // only start a new working cycle if we are at our known initial state or we don't know any initial state yet.
          if (this.initialAssociation === undefined || this.initialAssociation === from) {
            var cycle = new Cycle_1.Cycle(from, fromEnd, this.initialAssociation);
            cycle.addState(from, to, fromEnd, toStart);
            this.working = cycle;
          }
        };
        return Manager;
      }();
      exports.Manager = Manager;
    }, { "./Cycle": 31, "luxon": 22 }], 33: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var GPS = require("./src/GPS");
      exports.GPS = GPS;
      var WiFi = require("./src/WiFi");
      exports.WiFi = WiFi;
      var Motion = require("./src/Motion");
      exports.Motion = Motion;
      var VisitAction_1 = require("./src/VisitAction");
      exports.VisitAction = VisitAction_1.VisitAction;
      var StateManager_1 = require("./src/StateManager");
      exports.State = StateManager_1.State;
      exports.StateType = StateManager_1.StateType;
      exports.PlaceState = StateManager_1.PlaceState;
      exports.TripState = StateManager_1.TripState;
      exports.UnknownState = StateManager_1.UnknownState;
      var DwellSummary_1 = require("./src/DwellSummary");
      exports.DwellSummary = DwellSummary_1.default;
      var TripSummary_1 = require("./src/TripSummary");
      exports.TripSummary = TripSummary_1.default;
    }, { "./src/DwellSummary": 34, "./src/GPS": 35, "./src/Motion": 36, "./src/StateManager": 37, "./src/TripSummary": 39, "./src/VisitAction": 40, "./src/WiFi": 41 }], 34: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var rug = require("textile-rug");
      var Summary_1 = require("./Summary");

      var DwellSummary = function (_Summary_1$default) {
        _inherits(DwellSummary, _Summary_1$default);

        _createClass(DwellSummary, null, [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json) {
              return;
            }
            try {
              return new DwellSummary(json.start, json.end, json.place);
            } catch (error) {
              rug.log(error.toString(), "Error parsing DwellSummary");
            }
          }
        }]);

        function DwellSummary(start, end, place) {
          _classCallCheck(this, DwellSummary);

          var _this10 = _possibleConstructorReturn(this, (DwellSummary.__proto__ || Object.getPrototypeOf(DwellSummary)).call(this, start, end));

          _this10.place = place;
          return _this10;
        }

        return DwellSummary;
      }(Summary_1.default);

      exports.default = DwellSummary;
    }, { "./Summary": 38, "textile-rug": 57 }], 35: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var geo = require("geolib");
      var rug = require("textile-rug");
      var DwellSummary_1 = require("./DwellSummary");
      var TripSummary_1 = require("./TripSummary");
      var VisitAction_1 = require("./VisitAction");
      var Motion_1 = require("./Motion");
      var StateManager_1 = require("./StateManager");
      var luxon_1 = require("luxon");

      var Manager = function (_StateManager_1$State) {
        _inherits(Manager, _StateManager_1$State);

        function Manager() {
          _classCallCheck(this, Manager);

          var _this11 = _possibleConstructorReturn(this, (Manager.__proto__ || Object.getPrototypeOf(Manager)).apply(this, arguments));

          _this11.type = "gps";
          return _this11;
        }

        _createClass(Manager, [{
          key: "add",
          value: function add(event, place) {
            switch (event.action.type) {
              case VisitAction_1.VisitAction.Type.arrive:
                // If we're already at a place and it's the same as the new arrival, ignore the new arrival
                if (this.state instanceof StateManager_1.PlaceState && this.state.at === place) {
                  return false;
                }
                if (!event.action.arrivalTime) {
                  return false;
                }
                // If we were on a trip, create a trip summary
                if (this.state instanceof StateManager_1.TripState) {
                  // Add arrival point to route
                  var arrival = {
                    timestamp: event.action.arrivalTime,
                    location: event.location
                  };
                  this.updateTrip(arrival);
                  var tripSummary = new TripSummary_1.default(this.state.started, event.action.arrivalTime, this.state.from, place, this.state.dwellSummary, this.state.distance, Motion_1.ActivityRecord.primaryMode(this.state.activityRecords || []));
                  // Update current state to "place" w/ summary
                  this.state = new StateManager_1.PlaceState(event.action.arrivalTime, place, tripSummary);
                  // Publish trip summary
                  this.publish("trips.gps.summary", tripSummary);
                  break;
                }
                // Update current state to "place"
                this.state = new StateManager_1.PlaceState(event.action.arrivalTime, place);
                break;
              case VisitAction_1.VisitAction.Type.depart:
                // If we somehow get another departure for a trip we're already on, ignore the new departure
                if (this.state instanceof StateManager_1.TripState && this.state.from === place) {
                  return false;
                }
                if (!event.action.departureTime) {
                  return false;
                }
                // Create an origin for the trip
                var departure = {
                  timestamp: event.action.departureTime,
                  location: event.location
                };
                // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
                if (this.state instanceof StateManager_1.PlaceState && this.state.at === place) {
                  var dwellSummary = new DwellSummary_1.default(this.state.started, event.action.departureTime, this.state.at);
                  // Update current state to "trip" w/ summary
                  this.state = new StateManager_1.TripState(event.action.departureTime, place, dwellSummary, [departure], 0, []);
                  // Publish dwell summary
                  this.publish("places.gps.summary", dwellSummary);
                  break;
                }
                // Update current state to "trip"
                this.state = new StateManager_1.TripState(event.action.departureTime, place, undefined, [departure], 0, []);
                break;
            }
            this.publishChange();
            return true;
          }
        }, {
          key: "updateTrip",
          value: function updateTrip(point, activityRecords) {
            // Only in trip state
            if (this.state instanceof StateManager_1.TripState) {
              if (!this.state.route) {
                this.state.route = [];
              }
              if (this.state.route.length > 0) {
                var origin = this.state.route[this.state.route.length - 1];
                if (!this.state.distance) {
                  this.state.distance = 0;
                }
                this.state.distance += geo.getDistance(origin.location, point.location);
              }
              this.state.route.push(point);
              activityRecords = activityRecords || [];
              if (!this.state.activityRecords) {
                this.state.activityRecords = [];
              }
              var _iteratorNormalCompletion11 = true;
              var _didIteratorError11 = false;
              var _iteratorError11 = undefined;

              try {
                for (var _iterator11 = activityRecords[Symbol.iterator](), _step11; !(_iteratorNormalCompletion11 = (_step11 = _iterator11.next()).done); _iteratorNormalCompletion11 = true) {
                  var record = _step11.value;

                  this.state.activityRecords.push(record);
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

              this.publish("trips.gps.waypoint", {
                route: this.state.route,
                distance: this.state.started,
                duration: this.duration(luxon_1.DateTime.local().toISO()),
                mode: Motion_1.ActivityRecord.primaryMode(this.state.activityRecords)
              });
            }
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(json) {
            try {
              return StateManager_1.StateManager._fromJSON(Manager, json);
            } catch (error) {
              rug.log(error.toString(), "Error parsing GPS.Manager");
              return new Manager();
            }
          }
        }]);

        return Manager;
      }(StateManager_1.StateManager);

      exports.Manager = Manager;
    }, { "./DwellSummary": 34, "./Motion": 36, "./StateManager": 37, "./TripSummary": 39, "./VisitAction": 40, "geolib": 21, "luxon": 22, "textile-rug": 57 }], 36: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var rug = require("textile-rug");
      var ActivityType;
      (function (ActivityType) {
        ActivityType["unknown"] = "unknown";
        ActivityType["stationary"] = "stationary";
        ActivityType["walking"] = "walking";
        ActivityType["running"] = "running";
        ActivityType["automotive"] = "automotive";
        ActivityType["cycling"] = "cycling";
      })(ActivityType = exports.ActivityType || (exports.ActivityType = {}));
      var ActivityConfidence;
      (function (ActivityConfidence) {
        ActivityConfidence[ActivityConfidence["low"] = 0] = "low";
        ActivityConfidence[ActivityConfidence["medium"] = 1] = "medium";
        ActivityConfidence[ActivityConfidence["high"] = 2] = "high";
      })(ActivityConfidence = exports.ActivityConfidence || (exports.ActivityConfidence = {}));

      var ActivityRecord = function () {
        _createClass(ActivityRecord, [{
          key: "activity",
          get: function get() {
            if (this.walking) {
              return ActivityType.walking;
            } else if (this.running) {
              return ActivityType.running;
            } else if (this.cycling) {
              return ActivityType.cycling;
            } else if (this.automotive) {
              return ActivityType.automotive; // Should be before stationary since both may be true
            } else if (this.stationary) {
              return ActivityType.stationary;
            } else {
              return ActivityType.unknown;
            }
          }
        }, {
          key: "hasKnownType",
          get: function get() {
            return !this.unknown && (this.stationary || this.walking || this.running || this.automotive || this.cycling);
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json) {
              return;
            }
            try {
              return new ActivityRecord(json.stationary, json.walking, json.running, json.automotive, json.cycling, json.unknown, json.timestamp, json.confidence);
            } catch (error) {
              rug.log(error.toString(), "Error parsing ActivityRecord");
            }
          }
        }, {
          key: "fromCompactJSON",
          value: function fromCompactJSON(json) {
            if (!json) {
              return;
            }
            try {
              return new ActivityRecord(json.value[0] === 1, json.value[1] === 1, json.value[2] === 1, json.value[3] === 1, json.value[4] === 1, json.value[5] === 1, json.timestamp, json.confidence);
            } catch (error) {
              rug.log(error.toString(), "Error parsing compact ActivityRecord");
            }
          }
        }, {
          key: "primaryMode",
          value: function primaryMode(records) {
            var counts = [0, 0, 0, 0, 0];
            var _iteratorNormalCompletion12 = true;
            var _didIteratorError12 = false;
            var _iteratorError12 = undefined;

            try {
              for (var _iterator12 = records[Symbol.iterator](), _step12; !(_iteratorNormalCompletion12 = (_step12 = _iterator12.next()).done); _iteratorNormalCompletion12 = true) {
                var record = _step12.value;

                if (record.confidence !== ActivityConfidence.high) {
                  continue;
                }
                switch (record.activity) {
                  case ActivityType.stationary:
                    counts[0] += 1;
                    break;
                  case ActivityType.walking:
                    counts[1] += 1;
                    break;
                  case ActivityType.running:
                    counts[2] += 1;
                    break;
                  case ActivityType.automotive:
                    counts[3] += 1;
                    break;
                  case ActivityType.cycling:
                    counts[4] += 1;
                    break;
                  case ActivityType.unknown:
                    break;
                }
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

            var sum = counts.reduce(function (total, count) {
              return total + count;
            });
            if (sum === 0) {
              return ActivityType.unknown;
            }
            var index = counts.reduce(function (max, x, i, arr) {
              return x > arr[max] ? i : max;
            }, 0);
            switch (index) {
              case 0:
                return ActivityType.stationary;
              case 1:
                return ActivityType.walking;
              case 2:
                return ActivityType.running;
              case 3:
                return ActivityType.automotive;
              case 4:
                return ActivityType.cycling;
              default:
                return ActivityType.unknown;
            }
          }
        }]);

        function ActivityRecord(stationary, walking, running, automotive, cycling, unknown, timestamp, confidence) {
          _classCallCheck(this, ActivityRecord);

          this.stationary = stationary;
          this.walking = walking;
          this.running = running;
          this.automotive = automotive;
          this.cycling = cycling;
          this.unknown = unknown;
          this.timestamp = timestamp;
          this.confidence = confidence;
        }

        _createClass(ActivityRecord, [{
          key: "compact",
          value: function compact() {
            return {
              timestamp: this.timestamp,
              value: [this.stationary ? 1 : 0, this.walking ? 1 : 0, this.running ? 1 : 0, this.automotive ? 1 : 0, this.cycling ? 1 : 0, this.unknown ? 1 : 0],
              confidence: this.confidence
            };
          }
        }]);

        return ActivityRecord;
      }();

      exports.ActivityRecord = ActivityRecord;
    }, { "textile-rug": 57 }], 37: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var rug = require("textile-rug");
      var TripSummary_1 = require("./TripSummary");
      var DwellSummary_1 = require("./DwellSummary");
      var Motion_1 = require("./Motion");
      var luxon_1 = require("luxon");
      var StateType;
      (function (StateType) {
        StateType["place"] = "place";
        StateType["trip"] = "trip";
        StateType["unknown"] = "unknown";
      })(StateType = exports.StateType || (exports.StateType = {}));

      var State = function State(type) {
        _classCallCheck(this, State);

        this.type = type;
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

        function PlaceState(started, at, tripSummary) {
          _classCallCheck(this, PlaceState);

          var _this13 = _possibleConstructorReturn(this, (PlaceState.__proto__ || Object.getPrototypeOf(PlaceState)).call(this, StateType.place));

          _this13.started = started;
          _this13.at = at;
          _this13.tripSummary = tripSummary;
          return _this13;
        }

        return PlaceState;
      }(State);

      exports.PlaceState = PlaceState;

      var TripState = function (_State3) {
        _inherits(TripState, _State3);

        function TripState(started, from, dwellSummary, route, distance, activityRecords) {
          _classCallCheck(this, TripState);

          var _this14 = _possibleConstructorReturn(this, (TripState.__proto__ || Object.getPrototypeOf(TripState)).call(this, StateType.trip));

          _this14.started = started;
          _this14.from = from;
          _this14.dwellSummary = dwellSummary;
          _this14.route = route;
          _this14.distance = distance;
          _this14.activityRecords = activityRecords;
          return _this14;
        }

        return TripState;
      }(State);

      exports.TripState = TripState;

      var StateManager = function () {
        function StateManager(state) {
          _classCallCheck(this, StateManager);

          this.type = "base";
          this.state = state || new UnknownState();
        }

        _createClass(StateManager, [{
          key: "add",
          value: function add(event, place) {
            return false;
          }
        }, {
          key: "duration",
          value: function duration(since) {
            if (this.state instanceof PlaceState || this.state instanceof TripState) {
              return luxon_1.DateTime.fromISO(since).diff(luxon_1.DateTime.fromISO(this.state.started)).as("milliseconds");
            }
          }
        }, {
          key: "association",
          value: function association() {
            if (this.state instanceof PlaceState) {
              return this.state.at;
            } else if (this.state instanceof TripState) {
              return this.state.from;
            }
            return;
          }
        }, {
          key: "handleMerge",
          value: function handleMerge(updated, removed) {
            if (this.state instanceof PlaceState) {
              // Handle trip summary
              if (this.state.tripSummary) {
                if (this.state.tripSummary.fromDwell && this.state.tripSummary.fromDwell.place === removed) {
                  this.state.tripSummary.fromDwell.place = updated;
                }
                if (this.state.tripSummary.from === removed) {
                  this.state.tripSummary.from = updated;
                }
                if (this.state.tripSummary.to === removed) {
                  this.state.tripSummary.to = updated;
                }
              }
              // Handle at
              if (this.state.at === removed) {
                this.state.at = updated;
              }
            }
            if (this.state instanceof TripState) {
              // Handle dwell summary
              if (this.state.dwellSummary) {
                if (this.state.dwellSummary.place === removed) {
                  this.state.dwellSummary.place = updated;
                }
              }
              // Handle from
              if (this.state.from === removed) {
                this.state.from = updated;
              }
            }
          }
        }, {
          key: "handleRemove",
          value: function handleRemove(place) {
            if (this.state instanceof PlaceState) {
              // Handle trip summary
              var tripSummary = this.state.tripSummary;
              if (tripSummary) {
                if (tripSummary.fromDwell && tripSummary.fromDwell.place === place) {
                  tripSummary.fromDwell = undefined;
                  this.state.tripSummary = tripSummary;
                }
                if (tripSummary.from === place) {
                  this.state.tripSummary = undefined;
                }
                if (tripSummary.to === place) {
                  this.state.tripSummary = undefined;
                }
              }
              // Handle at
              if (this.state.at === place) {
                this.state = new UnknownState();
              }
            }
            if (this.state instanceof TripState) {
              // Handle dwell summary
              if (this.state.dwellSummary) {
                if (this.state.dwellSummary.place === place) {
                  this.state.dwellSummary = undefined;
                }
              }
              // Handle from
              if (this.state.from === place) {
                this.state = new UnknownState();
              }
            }
          }
        }, {
          key: "publishChange",
          value: function publishChange() {
            // Handle place state
            if (this.state instanceof PlaceState) {
              if (this.state.tripSummary) {
                this.publish("trips." + this.type + ".end", {
                  association: [this.state.tripSummary.from, this.state.tripSummary.to].join("->"),
                  timestamp: this.state.tripSummary.end,
                  duration: this.state.tripSummary.duration
                });
              }
              this.publish("places." + this.type + ".start", {
                association: this.state.at,
                timestamp: this.state.started
              });
            }
            // Handle trip state
            if (this.state instanceof TripState) {
              if (this.state.dwellSummary) {
                this.publish("places." + this.type + ".end", {
                  association: this.state.dwellSummary.place,
                  timestamp: this.state.dwellSummary.end,
                  duration: this.state.dwellSummary.duration
                });
              }
              this.publish("trips." + this.type + ".start", {
                association: this.state.from,
                timestamp: this.state.started
              });
            }
          }
        }, {
          key: "publishCurrent",
          value: function publishCurrent(timestamp) {
            // Handle place state
            if (this.state instanceof PlaceState) {
              var data = {
                association: this.state.at,
                timestamp: timestamp,
                duration: this.duration(timestamp)
              };
              this.publish("places." + this.type + ".touch", data);
            }
            // Handle trip state
            if (this.state instanceof TripState) {
              var _data = {
                association: this.state.from,
                timestamp: timestamp,
                duration: this.duration(timestamp)
              };
              this.publish("trips." + this.type + ".touch", _data);
            }
          }
        }, {
          key: "publish",
          value: function publish(name, data) {
            rug.log(data, name);
          }
        }], [{
          key: "_fromJSON",
          value: function _fromJSON(type, json) {
            if (!json || !json.state) {
              return new type();
            }
            if (json.state.type === "place") {
              var state = new PlaceState(json.state.started, json.state.at, TripSummary_1.default.fromJSON(json.state.tripSummary));
              return new type(state);
            }
            if (json.state.type === "trip") {
              var _state = new TripState(json.state.started, json.state.from, DwellSummary_1.default.fromJSON(json.state.dwellSummary), (json.state.route || []).map(function (point) {
                return { timestamp: point.timestamp, location: point.location };
              }), json.state.distance, (json.state.activityRecords || []).map(function (record) {
                return Motion_1.ActivityRecord.fromJSON(record);
              }).filter(function (record) {
                return !!record;
              }));
              return new type(_state);
            }
            return new type();
          }
        }]);

        return StateManager;
      }();

      exports.StateManager = StateManager;
    }, { "./DwellSummary": 34, "./Motion": 36, "./TripSummary": 39, "luxon": 22, "textile-rug": 57 }], 38: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var luxon_1 = require("luxon");

      var Summary = function () {
        _createClass(Summary, [{
          key: "duration",
          get: function get() {
            return luxon_1.DateTime.fromISO(this.end).diff(luxon_1.DateTime.fromISO(this.start)).as("milliseconds");
          }
        }]);

        function Summary(start, end) {
          _classCallCheck(this, Summary);

          this.start = start;
          this.end = end;
        }

        return Summary;
      }();

      exports.default = Summary;
    }, { "luxon": 22 }], 39: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var rug = require("textile-rug");
      var Summary_1 = require("./Summary");
      var DwellSummary_1 = require("./DwellSummary");

      var TripSummary = function (_Summary_1$default2) {
        _inherits(TripSummary, _Summary_1$default2);

        _createClass(TripSummary, null, [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json) {
              return;
            }
            try {
              return new TripSummary(json.start, json.end, json.from, json.to, DwellSummary_1.default.fromJSON(json.fromDwell), json.distance, json.mode);
            } catch (error) {
              rug.log(error.toString(), "Error parsing TripSummary");
            }
          }
        }]);

        function TripSummary(start, end, from, to, fromDwell, distance, mode) {
          _classCallCheck(this, TripSummary);

          var _this15 = _possibleConstructorReturn(this, (TripSummary.__proto__ || Object.getPrototypeOf(TripSummary)).call(this, start, end));

          _this15.from = from;
          _this15.to = to;
          _this15.fromDwell = fromDwell;
          _this15.distance = distance;
          _this15.mode = mode;
          return _this15;
        }

        return TripSummary;
      }(Summary_1.default);

      exports.default = TripSummary;
    }, { "./DwellSummary": 34, "./Summary": 38, "textile-rug": 57 }], 40: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var VisitAction;
      (function (VisitAction) {
        var Type = void 0;
        (function (Type) {
          Type["arrive"] = "arrive";
          Type["depart"] = "depart";
        })(Type = VisitAction.Type || (VisitAction.Type = {}));
      })(VisitAction = exports.VisitAction || (exports.VisitAction = {}));
    }, {}], 41: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var DwellSummary_1 = require("./DwellSummary");
      var TripSummary_1 = require("./TripSummary");
      var VisitAction_1 = require("./VisitAction");
      var StateManager_1 = require("./StateManager");
      var luxon_1 = require("luxon");
      var rug = require("textile-rug");

      var Manager = function (_StateManager_1$State2) {
        _inherits(Manager, _StateManager_1$State2);

        function Manager() {
          _classCallCheck(this, Manager);

          var _this16 = _possibleConstructorReturn(this, (Manager.__proto__ || Object.getPrototypeOf(Manager)).apply(this, arguments));

          _this16.type = "wifi";
          return _this16;
        }

        _createClass(Manager, [{
          key: "add",
          value: function add(event, place) {
            switch (event.action.type) {
              case VisitAction_1.VisitAction.Type.arrive:
                // If we're already at a place and it's the same as the new arrival, ignore the new arrival
                if (this.state instanceof StateManager_1.PlaceState && this.state.at === place) {
                  return false;
                }
                if (!event.action.arrivalTime) {
                  return false;
                }
                // If we were on a trip, create a trip summary
                if (this.state instanceof StateManager_1.TripState) {
                  var tripSummary = new TripSummary_1.default(this.state.started, event.action.arrivalTime, this.state.from, place, this.state.dwellSummary);
                  // Update current state to "place" w/ summary
                  this.state = new StateManager_1.PlaceState(event.action.arrivalTime, place, tripSummary);
                  // Publish trip summary
                  this.publish("trips.wifi.summary", tripSummary);
                  break;
                }
                // Update current state to "place"
                this.state = new StateManager_1.PlaceState(event.action.arrivalTime, place);
                break;
              case VisitAction_1.VisitAction.Type.depart:
                // If we somehow get another departure for a trip we're already on, ignore the new departure
                if (this.state instanceof StateManager_1.TripState && this.state.from === place) {
                  return false;
                }
                if (!event.action.departureTime) {
                  return false;
                }
                // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
                if (this.state instanceof StateManager_1.PlaceState && this.state.at === place) {
                  var dwellSummary = new DwellSummary_1.default(this.state.started, event.action.departureTime, this.state.at);
                  // Update current state to "trip" w/ summary
                  this.state = new StateManager_1.TripState(event.action.departureTime, place, dwellSummary);
                  // Publish dwell summary
                  this.publish("places.wifi.summary", dwellSummary);
                  break;
                }
                // Update current state to "trip"
                this.state = new StateManager_1.TripState(event.action.departureTime, place);
                break;
            }
            this.publishChange();
            return true;
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(json) {
            try {
              return StateManager_1.StateManager._fromJSON(Manager, json);
            } catch (error) {
              rug.log(error.toString(), "Error parsing WiFi.Manager");
              return new Manager();
            }
          }
        }]);

        return Manager;
      }(StateManager_1.StateManager);

      exports.Manager = Manager;

      var Visits = function () {
        function Visits(records) {
          _classCallCheck(this, Visits);

          this.records = records;
        }

        _createClass(Visits, [{
          key: "update",
          value: function update(record) {
            this.detectedPair = undefined;
            if (!record) {
              // No record, depart
              return this.depart();
            }
            if (!this.records) {
              // First record, we can arrive
              return this.arrive(record);
            }
            if (this.records.latest.bssid === record.bssid) {
              // Nothing changed, update latest
              this.records = { latest: record, arrival: this.records.arrival };
              return;
            }
            // See if we are flipping between two access points of same wifi
            if (Visits.areSimilarSSID(this.records.latest.ssid, record.ssid) && luxon_1.DateTime.fromISO(record.timestamp).diff(luxon_1.DateTime.fromISO(this.records.latest.timestamp)).as("seconds") < Visits.maxPairInterval) {
              this.detectedPair = { first: this.records.latest, second: record };
            }
            // We're at a different place than last cycle
            return this.arrive(record);
          }
        }, {
          key: "arrive",
          value: function arrive(record) {
            this.records = { latest: record, arrival: record };
            return {
              action: {
                type: VisitAction_1.VisitAction.Type.arrive,
                arrivalTime: record.timestamp
              },
              bssid: record.bssid,
              ssid: record.ssid
            };
          }
        }, {
          key: "depart",
          value: function depart() {
            if (!this.records) {
              return;
            }
            var event = {
              action: {
                type: VisitAction_1.VisitAction.Type.depart,
                arrivalTime: this.records.arrival.timestamp,
                departureTime: this.records.latest.timestamp
              },
              bssid: this.records.arrival.bssid,
              ssid: this.records.arrival.ssid
            };
            this.records = undefined;
            return event;
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json) {
              return new Visits();
            }
            try {
              return new Visits(json.records);
            } catch (error) {
              rug.log(error, "Error parsing WiFi.Visits");
              return new Visits();
            }
          }
        }, {
          key: "areSimilarSSID",
          value: function areSimilarSSID(ssid1, ssid2) {
            return Visits.sanitizeSSID(ssid1) === Visits.sanitizeSSID(ssid2);
          }
        }, {
          key: "sanitizeSSID",
          value: function sanitizeSSID(ssid) {
            return ssid.replace(/guest|public|private|2.4ghz|2.4g|5ghz|5g/ig, "").toLowerCase().trim();
          }
        }]);

        return Visits;
      }();

      Visits.maxPairInterval = 1200;
      exports.Visits = Visits;
    }, { "./DwellSummary": 34, "./StateManager": 37, "./TripSummary": 39, "./VisitAction": 40, "luxon": 22, "textile-rug": 57 }], 42: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var Places = require("./src/Places");
      exports.Places = Places;
    }, { "./src/Places": 43 }], 43: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var uuid = require("uuid/v4");
      var pubsub = require("pubsub-js");
      var geo = require("geolib");
      var rug = require("textile-rug");
      var textile_needlepoint_1 = require("textile-needlepoint");
      var luxon_1 = require("luxon");
      var SourceType;
      (function (SourceType) {
        SourceType["arrival"] = "arrival";
        SourceType["departure"] = "departure";
        SourceType["learned"] = "learned";
      })(SourceType = exports.SourceType || (exports.SourceType = {}));

      var Manager = function () {
        function Manager(places) {
          _classCallCheck(this, Manager);

          this.places = places;
        }

        _createClass(Manager, [{
          key: "add",

          /**
           * Update the Place Manager with a new Place. Returns the ID it should be referenced by.
           * @param {VisitEvent} event
           * @param {string} timestamp?
           * @returns {string | undefined}
           */
          value: function add(event, timestamp) {
            var place = Manager.createPlace(event, timestamp);
            if (!place) {
              return;
            }
            // Step 1
            this.mergeChildren(place.updated);
            // Step 2
            this.mergeNeighbors(place.updated);
            // Step 3
            this.removeSatellites(place.updated);
            // Try to find a parent
            var parentDistance = this.getParent(place);
            var parentId = void 0;
            if (parentDistance) {
              // Get the parent id, or deep parent id if it exists
              parentId = parentDistance.place.parent || parentDistance.place.id;
              place.parent = parentId;
              place.neighbor = parentId;
              place.neighborDistance = parentDistance.distance;
            }
            // Add the new place
            this.places.push(place);
            // Update distances
            this.recalculateNeighbors();
            return parentId || place.id;
          }
          /**
           * Public method to find a Place by its ID
           * @param {string} byId
           * @returns {Place}
           */

        }, {
          key: "find",
          value: function find(byId) {
            return this.places.find(function (p) {
              return p.id === byId;
            });
          }
          /**
           * A computationally cheap method for getting a nearby set
           * @param {Place} place
           * @param {number} radius
           * @returns {Place[]}
           */

        }, {
          key: "approximateNeighbors",
          value: function approximateNeighbors(place, radius) {
            return this.places.filter(function (x) {
              var distance = geo.getDistanceSimple(place.location, x.location);
              return distance < radius;
            });
          }
          /**
           * Returns the most likely, if any, parent of a given place
           * @param {Place} place
           * @returns {DistanceMeasure | undefined}
           */

        }, {
          key: "getParent",
          value: function getParent(place) {
            var nearbyPlaces = this.approximateNeighbors(place, Manager.NEARBY_THRESHOLD);
            var distances = [];
            switch (place.source) {
              case SourceType.arrival:
                // Look for a non-arrival within threshold
                distances = Manager.distancesFrom(place, nearbyPlaces, function (x) {
                  return x.source !== SourceType.arrival;
                }, Manager.ARRIVAL_PARENT_NONARRIVAL_THRESHOLD);
                if (distances[0]) {
                  return distances[0];
                }
                // Look for an arrival within threshold
                distances = Manager.distancesFrom(place, nearbyPlaces, function (x) {
                  return x.source === SourceType.arrival;
                }, Manager.ARRIVAL_PARENT_ARRIVAL_THRESHOLD);
                if (distances[0]) {
                  return distances[0];
                }
                break;
              case SourceType.departure:
              case SourceType.learned:
                // Look for an arrival within threshold
                distances = Manager.distancesFrom(place, nearbyPlaces, function (x) {
                  return x.source === SourceType.arrival;
                }, Manager.NONARRIVAL_PARENT_ARRIVAL_THRESHOLD);
                if (distances[0]) {
                  return distances[0];
                }
                // Look for a non-arrival within threshold
                // TODO: Scale this distance by the inverse of the two sizes
                distances = Manager.distancesFrom(place, nearbyPlaces, function (x) {
                  return x.source !== SourceType.arrival;
                }, Manager.NONARRIVAL_PARENT_NONARRIVAL_THRESHOLD);
                if (distances[0]) {
                  return distances[0];
                }
                break;
            }
          }
          /**
           * Merges two Places
           * @param {Place} parent
           * @param {Place} child
           * @param {number} updated
           */

        }, {
          key: "merge",
          value: function merge(parent, child, updated) {
            parent.updated = updated;
            parent.lastSeen = Manager.maxDate(parent.lastSeen, child.lastSeen);
            parent.location = parent.location === child.location ? parent.location : Manager.weightedMean(parent, child);
            parent.count += child.count;
            parent.mass += child.mass;
            parent.neighbor = undefined;
            parent.neighborDistance = undefined;
            parent.source = parent.source !== SourceType.arrival || child.source !== SourceType.arrival ? SourceType.learned : SourceType.arrival;
            // Update child's children
            var childsChildren = this.places.filter(function (x) {
              return x.parent === child.id;
            });
            var _iteratorNormalCompletion13 = true;
            var _didIteratorError13 = false;
            var _iteratorError13 = undefined;

            try {
              for (var _iterator13 = childsChildren[Symbol.iterator](), _step13; !(_iteratorNormalCompletion13 = (_step13 = _iterator13.next()).done); _iteratorNormalCompletion13 = true) {
                var childsChild = _step13.value;

                childsChild.updated = updated;
                childsChild.parent = parent.id;
                childsChild.neighbor = undefined;
                childsChild.neighborDistance = undefined;
              }
              // Update child's neighbors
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

            var childsNeighbors = this.places.filter(function (x) {
              return x.neighbor === child.id;
            });
            var _iteratorNormalCompletion14 = true;
            var _didIteratorError14 = false;
            var _iteratorError14 = undefined;

            try {
              for (var _iterator14 = childsNeighbors[Symbol.iterator](), _step14; !(_iteratorNormalCompletion14 = (_step14 = _iterator14.next()).done); _iteratorNormalCompletion14 = true) {
                var childsNeighbor = _step14.value;

                childsNeighbor.neighbor = undefined;
                childsNeighbor.neighborDistance = undefined;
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

            pubsub.publishSync("places.merge", { updated: parent.id, removed: child.id });
            // Finally, remove the child
            this.remove(child);
            // TODO: Update any with parent as child to be new parent
            // TODO: Store the parent?
          }
          /**
           * Merges any available children Places into their parent Places
           * @param {string} updated
           */

        }, {
          key: "mergeChildren",
          value: function mergeChildren(updated) {
            var children = this.places.filter(function (p) {
              return p.parent;
            });
            var _iteratorNormalCompletion15 = true;
            var _didIteratorError15 = false;
            var _iteratorError15 = undefined;

            try {
              for (var _iterator15 = children[Symbol.iterator](), _step15; !(_iteratorNormalCompletion15 = (_step15 = _iterator15.next()).done); _iteratorNormalCompletion15 = true) {
                var child = _step15.value;

                if (child.parent) {
                  var parent = this.find(child.parent);
                  if (parent && Manager.mergeable(parent, child)) {
                    this.merge(parent, child, updated);
                  } else {
                    child.parent = undefined;
                    child.neighbor = undefined;
                    child.neighborDistance = undefined;
                  }
                } else {
                  child.neighbor = undefined;
                  child.neighborDistance = undefined;
                }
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
          }
          /**
           * Merges any closely growing Places
           * @param {string} updated
           */

        }, {
          key: "mergeNeighbors",
          value: function mergeNeighbors(updated) {
            var places = this.places.filter(function (x) {
              return x.neighbor && x.neighborDistance && x.neighborDistance < Manager.NEARBY_THRESHOLD;
            });
            var _iteratorNormalCompletion16 = true;
            var _didIteratorError16 = false;
            var _iteratorError16 = undefined;

            try {
              for (var _iterator16 = places[Symbol.iterator](), _step16; !(_iteratorNormalCompletion16 = (_step16 = _iterator16.next()).done); _iteratorNormalCompletion16 = true) {
                var outer = _step16.value;

                if (outer.neighbor) {
                  var inner = this.find(outer.neighbor);
                  if (inner && Manager.mergeable(inner, outer)) {
                    if (inner.mass > outer.mass) {
                      this.merge(inner, outer, updated);
                    } else {
                      this.merge(outer, inner, updated);
                    }
                  }
                }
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
          }
          /**
           * Recalculates and updates any Places that lack a neighbor
           */

        }, {
          key: "recalculateNeighbors",
          value: function recalculateNeighbors() {
            var _this17 = this;

            var loners = this.places.filter(function (x) {
              return !x.neighbor;
            });

            var _loop = function _loop(place) {
              var distances = Manager.distancesFrom(place, _this17.places, function (x) {
                return x.id !== place.id;
              });
              if (distances.length > 0) {
                place.neighbor = distances[0].place.id;
                place.neighborDistance = distances[0].distance;
              }
            };

            var _iteratorNormalCompletion17 = true;
            var _didIteratorError17 = false;
            var _iteratorError17 = undefined;

            try {
              for (var _iterator17 = loners[Symbol.iterator](), _step17; !(_iteratorNormalCompletion17 = (_step17 = _iterator17.next()).done); _iteratorNormalCompletion17 = true) {
                var place = _step17.value;

                _loop(place);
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
          }
          /**
           * Removes a Place from Places
           * @param {Place} child
           */

        }, {
          key: "remove",
          value: function remove(child) {
            var childIndex = this.places.indexOf(child, 0);
            if (childIndex > -1) {
              this.places.splice(childIndex, 1);
              pubsub.publishSync("places.remove", child.id);
            }
          }
          /**
           * Removes old satellites
           * @param {string} updated
           */

        }, {
          key: "removeSatellites",
          value: function removeSatellites(updated) {
            var _this18 = this;

            if (this.places.length <= 1) {
              return;
            }
            var datetime = luxon_1.DateTime.fromISO(updated);
            var satellites = this.places.filter(function (x) {
              var diff = datetime.diff(luxon_1.DateTime.fromISO(x.lastSeen)).as("seconds");
              // Include week-old and small satellites
              if (x.mass < Manager.STALE_SATELITTE_MASS_THRESHOLD && diff > Manager.STALE_SATELITTE_AGE_THRESHOLD) {
                return true;
              }
              // Include two-day old arrivals that never learned
              return x.source === SourceType.arrival && diff > Manager.UNPAIRED_ARRIVAL_AGE_THRESHOLD;
            });

            var _loop2 = function _loop2(satellite) {
              // Clean up neighbors
              var neighbors = _this18.places.filter(function (x) {
                return x.neighbor === satellite.id;
              });
              var _iteratorNormalCompletion19 = true;
              var _didIteratorError19 = false;
              var _iteratorError19 = undefined;

              try {
                for (var _iterator19 = neighbors[Symbol.iterator](), _step19; !(_iteratorNormalCompletion19 = (_step19 = _iterator19.next()).done); _iteratorNormalCompletion19 = true) {
                  var neighbor = _step19.value;

                  neighbor.updated = updated;
                  neighbor.parent = undefined;
                  neighbor.neighbor = undefined;
                  neighbor.neighborDistance = undefined;
                }
                // Try to merge with its parent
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

              if (satellite.parent) {
                var parent = _this18.find(satellite.parent);
                if (parent) {
                  _this18.merge(parent, satellite, updated);
                  return "continue";
                }
                // Try to merge with its neighbor
              } else if (satellite.neighbor) {
                var _neighbor = _this18.find(satellite.neighbor);
                if (_neighbor && Manager.mergeable(_neighbor, satellite)) {
                  _this18.merge(_neighbor, satellite, updated);
                  return "continue";
                }
              }
              // All else fails... remove it
              _this18.remove(satellite);
            };

            var _iteratorNormalCompletion18 = true;
            var _didIteratorError18 = false;
            var _iteratorError18 = undefined;

            try {
              for (var _iterator18 = satellites[Symbol.iterator](), _step18; !(_iteratorNormalCompletion18 = (_step18 = _iterator18.next()).done); _iteratorNormalCompletion18 = true) {
                var satellite = _step18.value;

                var _ret2 = _loop2(satellite);

                if (_ret2 === "continue") continue;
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
          }
        }], [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json || !json.places) {
              return new Manager([]);
            }
            try {
              return new Manager(json.places);
            } catch (error) {
              rug.log(error.toString(), "Error parsing Places.Manager");
              return new Manager([]);
            }
          }
          /**
           * Creates a new Place
           * @param {VisitEvent} input
           * @param {string} timestamp?
           * @returns {Place | undefined}
           */

        }, {
          key: "createPlace",
          value: function createPlace(input, timestamp) {
            var id = uuid();
            var count = 1;
            var arrivalTime = input.action.arrivalTime || luxon_1.DateTime.local().toISO();
            var departureTime = input.action.departureTime || luxon_1.DateTime.local().toISO();
            switch (input.action.type) {
              case textile_needlepoint_1.VisitAction.Type.arrive:
                return {
                  id: id,
                  created: arrivalTime,
                  updated: timestamp || arrivalTime,
                  lastSeen: arrivalTime,
                  count: count,
                  mass: Manager.createMass(arrivalTime, arrivalTime),
                  location: input.location,
                  source: SourceType.arrival
                };
              case textile_needlepoint_1.VisitAction.Type.depart:
                return {
                  id: id,
                  created: arrivalTime,
                  updated: timestamp || departureTime,
                  lastSeen: departureTime,
                  count: count,
                  mass: Manager.createMass(arrivalTime, departureTime),
                  location: input.location,
                  source: SourceType.departure
                };
              default:
                return;
            }
          }
          /**
           * Calculates a standard mass for a duration dwelled at a place
           * @param {string} start
           * @param {string} end
           * @returns {number}
           */

        }, {
          key: "createMass",
          value: function createMass(start, end) {
            var duration = luxon_1.DateTime.fromISO(end).diff(luxon_1.DateTime.fromISO(start)).as("minutes");
            if (duration <= 0) {
              return 1;
            }
            return Math.ceil(duration * Manager.MASS_PER_MINUTE);
          }
          /**
           * Calculates a weighted location from two Places
           * @param {Place} parent
           * @param {Place} child
           * @returns {GPS.Location}
           */

        }, {
          key: "weightedMean",
          value: function weightedMean(parent, child) {
            var mass = parent.mass + child.mass;
            return {
              timestamp: Manager.maxDate(parent.lastSeen, child.lastSeen),
              latitude: (parent.location.latitude * parent.mass + child.location.latitude * child.mass) / mass,
              longitude: (parent.location.longitude * parent.mass + child.location.longitude * child.mass) / mass,
              horizontalAccuracy: (parent.location.horizontalAccuracy + child.location.horizontalAccuracy) / 2.0,
              verticalAccuracy: parent.location.verticalAccuracy
            };
          }
          /**
           * Determines if two Places are mergeable by some simple heuristics
           * @param {Place} parent
           * @param {Place} child
           * @returns {boolean}
           */

        }, {
          key: "mergeable",
          value: function mergeable(parent, child) {
            var distance = geo.getDistance(parent.location, child.location);
            // Check if they are two close arrivals
            if (parent.source === SourceType.arrival && child.source === SourceType.arrival && distance < Manager.MERGEABLE_THRESHOLD_TWO_ARRIVALS) {
              return true;
            }
            // Check if at least one is an arrival
            if ((parent.source === SourceType.arrival || child.source === SourceType.arrival) && distance < Manager.MERGEABLE_THRESHOLD_ONE_ARRIVAL) {
              return true;
            }
            // Neither is an arrival
            return distance < Manager.MERGEABLE_THRESHOLD_ZERO_ARRIVAL;
          }
          /**
           * Returns distance measures from a Place to a list of Places
           * @param {Place} place
           * @param {Place[]} toPlaces
           * @param {Function} filter
           * @param {number} radius
           * @returns {DistanceMeasure[]}
           */

        }, {
          key: "distancesFrom",
          value: function distancesFrom(place, toPlaces) {
            var filter = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : function () {
              return true;
            };
            var radius = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : Infinity;

            return toPlaces.filter(filter).map(function (x) {
              return {
                place: x,
                distance: geo.getDistance(place.location, x.location)
              };
            }).filter(function (measure) {
              return measure.distance < radius;
            }).sort(function (a, b) {
              return a.distance - b.distance;
            });
          }
          /**
           * Returns the latest of the two dates
           * @param {string} first
           * @param {string} second
           * @returns {string}
           */

        }, {
          key: "maxDate",
          value: function maxDate(first, second) {
            var max = luxon_1.DateTime.max(luxon_1.DateTime.fromISO(first), luxon_1.DateTime.fromISO(second));
            return max ? max.toISO() : first;
          }
        }]);

        return Manager;
      }();

      Manager.MASS_PER_MINUTE = 0.2;
      Manager.NEARBY_THRESHOLD = 250; // (meters)
      Manager.ARRIVAL_PARENT_NONARRIVAL_THRESHOLD = 75; // (meters)
      Manager.ARRIVAL_PARENT_ARRIVAL_THRESHOLD = 50; // (meters)
      Manager.NONARRIVAL_PARENT_NONARRIVAL_THRESHOLD = 50; // (meters)
      Manager.NONARRIVAL_PARENT_ARRIVAL_THRESHOLD = 175; // (meters)
      Manager.MERGEABLE_THRESHOLD_ZERO_ARRIVAL = 50; // (meters)
      Manager.MERGEABLE_THRESHOLD_ONE_ARRIVAL = 100; // (meters)
      Manager.MERGEABLE_THRESHOLD_TWO_ARRIVALS = 50; // (meters)
      Manager.STALE_SATELITTE_AGE_THRESHOLD = 604800; // one week seconds
      Manager.STALE_SATELITTE_MASS_THRESHOLD = 7.5;
      Manager.UNPAIRED_ARRIVAL_AGE_THRESHOLD = 129600; // one and a half days seconds
      exports.Manager = Manager;
    }, { "geolib": 21, "luxon": 22, "pubsub-js": 24, "textile-needlepoint": 44, "textile-rug": 55, "uuid/v4": 75 }], 44: [function (require, module, exports) {
      arguments[4][33][0].apply(exports, arguments);
    }, { "./src/DwellSummary": 45, "./src/GPS": 46, "./src/Motion": 47, "./src/StateManager": 48, "./src/TripSummary": 50, "./src/VisitAction": 51, "./src/WiFi": 52, "dup": 33 }], 45: [function (require, module, exports) {
      arguments[4][34][0].apply(exports, arguments);
    }, { "./Summary": 49, "dup": 34, "textile-rug": 53 }], 46: [function (require, module, exports) {
      arguments[4][35][0].apply(exports, arguments);
    }, { "./DwellSummary": 45, "./Motion": 47, "./StateManager": 48, "./TripSummary": 50, "./VisitAction": 51, "dup": 35, "geolib": 21, "luxon": 22, "textile-rug": 53 }], 47: [function (require, module, exports) {
      arguments[4][36][0].apply(exports, arguments);
    }, { "dup": 36, "textile-rug": 53 }], 48: [function (require, module, exports) {
      arguments[4][37][0].apply(exports, arguments);
    }, { "./DwellSummary": 45, "./Motion": 47, "./TripSummary": 50, "dup": 37, "luxon": 22, "textile-rug": 53 }], 49: [function (require, module, exports) {
      arguments[4][38][0].apply(exports, arguments);
    }, { "dup": 38, "luxon": 22 }], 50: [function (require, module, exports) {
      arguments[4][39][0].apply(exports, arguments);
    }, { "./DwellSummary": 45, "./Summary": 49, "dup": 39, "textile-rug": 53 }], 51: [function (require, module, exports) {
      arguments[4][40][0].apply(exports, arguments);
    }, { "dup": 40 }], 52: [function (require, module, exports) {
      arguments[4][41][0].apply(exports, arguments);
    }, { "./DwellSummary": 45, "./StateManager": 48, "./TripSummary": 50, "./VisitAction": 51, "dup": 41, "luxon": 22, "textile-rug": 53 }], 53: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var log_1 = require("./src/log");
      exports.log = log_1.default;
    }, { "./src/log": 54 }], 54: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      function _log(input, message) {
        message = message ? message + ": " : "";
        var output = message + toString(input);
        if (typeof log === "function") {
          log(output);
        } else {
          /* tslint:disable */
          console.log(output);
          /* tslint:enable */
        }
      }
      exports.default = _log;
      function toString(input) {
        if ((typeof input === "undefined" ? "undefined" : _typeof2(input)) === "object") {
          return JSON.stringify(input, null, 2);
        } else {
          return input.toString();
        }
      }
    }, {}], 55: [function (require, module, exports) {
      arguments[4][53][0].apply(exports, arguments);
    }, { "./src/log": 56, "dup": 53 }], 56: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      function _log(input, message) {
        message = message ? message + ": " : "";
        if (typeof log === "function") {
          log(message + toString(input));
        } else {
          /* tslint:disable */
          console.log(message + toString(input));
          /* tslint:enable */
        }
      }
      exports.default = _log;
      function toString(input) {
        if ((typeof input === "undefined" ? "undefined" : _typeof2(input)) === "object") {
          return JSON.stringify(input);
        } else {
          return input.toString();
        }
      }
    }, {}], 57: [function (require, module, exports) {
      arguments[4][53][0].apply(exports, arguments);
    }, { "./src/log": 58, "dup": 53 }], 58: [function (require, module, exports) {
      arguments[4][54][0].apply(exports, arguments);
    }, { "dup": 54 }], 59: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var Tags = require("./src/Tags");
      exports.Tags = Tags;
    }, { "./src/Tags": 60 }], 60: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var Manager = /** @class */function () {
        function Manager(tags) {
          this.tags = tags;
        }
        Manager.prototype.add = function (association, created, unique, text, associatedValue, description, rank) {
          var tag = {
            association: association,
            associatedValue: associatedValue ? associatedValue : text,
            created: created,
            description: description ? description : "",
            rank: rank ? rank : 0,
            unique: unique,
            text: text
          };
          if (unique === true) {
            // Remove any tags with the same associatedValue
            this.removeByIndex(this.tags.map(function (t, idx) {
              if (t.associatedValue !== tag.associatedValue) {
                return -1;
              }
              return idx;
            }).filter(function (i) {
              return i >= 0;
            }));
          } else {
            // Remove any tags with the same associatedValue that thought they were unique
            this.removeByIndex(this.tags.map(function (t, idx) {
              if (t.associatedValue === tag.associatedValue && t.unique === true) {
                return idx;
              }
              return -1;
            }).filter(function (i) {
              return i >= 0;
            }));
          }
          this.tags.push(tag);
        };
        Manager.prototype.exists = function (tagValue, byAssociation) {
          var values = this.tags.filter(function (tag) {
            return tag.associatedValue === tagValue;
          });
          if (byAssociation !== undefined) {
            values = values.filter(function (tag) {
              return tag.association === byAssociation;
            });
          }
          return values.length > 0;
        };
        Manager.prototype.get = function (byAssociation) {
          return this.tags.filter(function (t) {
            return t.association === byAssociation;
          });
        };
        Manager.prototype.merge = function (association, withAssociation) {
          var merges = this.tags.filter(function (t) {
            return t.association === withAssociation;
          });
          var existingValues = this.tags.filter(function (t) {
            return t.association === association;
          }).map(function (t) {
            return t.associatedValue;
          });
          for (var _i = 0, merges_1 = merges; _i < merges_1.length; _i++) {
            var tag = merges_1[_i];
            if (existingValues.indexOf(tag.associatedValue) > -1) {
              // Drop the tag since it's a duplicate
              this.removeTag(tag);
            } else {
              // Update the old tag's association
              tag.association = association;
            }
          }
        };
        Manager.prototype.remove = function (byAssociation) {
          for (var _i = 0, _a = this.tags.filter(function (t) {
            return t.association === byAssociation;
          }); _i < _a.length; _i++) {
            var tag = _a[_i];
            this.removeTag(tag);
          }
        };
        Manager.prototype.removeByIndex = function (indices) {
          for (var i = indices.sort(function (a, b) {
            return a - b;
          }).length - 1; i >= 0; i--) {
            this.tags.splice(indices[i], 1);
          }
        };
        Manager.prototype.removeTag = function (tag) {
          var tagIndex = this.tags.indexOf(tag);
          if (tagIndex > -1) {
            this.tags.splice(tagIndex, 1);
          }
        };
        return Manager;
      }();
      exports.Manager = Manager;
    }, {}], 61: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var Transitions = require("./src/Transitions");
      exports.Transitions = Transitions;
    }, { "./src/Transitions": 62 }], 62: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var luxon_1 = require("luxon");
      var textile_weave_1 = require("textile-weave");

      var Manager = function () {
        _createClass(Manager, null, [{
          key: "getId",
          value: function getId(from, to) {
            return from + "->" + to;
          }
        }, {
          key: "calculateMeanBetween",
          value: function calculateMeanBetween(transition1, transition2) {
            var totalCount = transition2.count + transition1.count;
            return (transition1.between * transition1.count + transition2.between * transition2.count) / totalCount;
          }
          /**
           * Returns the latest of the two dates
           * @param {string} first
           * @param {string} second
           * @returns {string}
           */

        }, {
          key: "maxDate",
          value: function maxDate(first, second) {
            var max = luxon_1.DateTime.max(luxon_1.DateTime.fromISO(first), luxon_1.DateTime.fromISO(second));
            return max ? max.toISO() : first;
          }
        }]);

        function Manager(transitions) {
          _classCallCheck(this, Manager);

          this.transitions = transitions;
        }

        _createClass(Manager, [{
          key: "count",
          value: function count() {
            return this.transitions.map(function (value) {
              return value.count;
            }).reduce(function (previousValue, currentValue) {
              return previousValue + currentValue;
            }, 0);
          }
        }, {
          key: "getTransition",
          value: function getTransition(from, to) {
            var customId = Manager.getId(from, to);
            return this.transitions.find(function (value) {
              return value.id === customId;
            });
          }
        }, {
          key: "visitationCountFrom",
          value: function visitationCountFrom(from) {
            return this.queryFrom(from).map(function (value) {
              return value.count;
            }).reduce(function (previousValue, currentValue) {
              return previousValue + currentValue;
            }, 0);
          }
        }, {
          key: "visitationCountTo",
          value: function visitationCountTo(to) {
            return this.queryTo(to).map(function (value) {
              return value.count;
            }).reduce(function (previousValue, currentValue) {
              return previousValue + currentValue;
            }, 0);
          }
        }, {
          key: "queryFrom",
          value: function queryFrom(from) {
            return this.transitions.filter(function (x) {
              return x.from === from;
            });
          }
        }, {
          key: "queryTo",
          value: function queryTo(to) {
            return this.transitions.filter(function (x) {
              return x.to === to;
            });
          }
        }, {
          key: "rankOutboundPercentileForPlaceId",
          value: function rankOutboundPercentileForPlaceId(id, limit) {
            var counts = {};
            var _iteratorNormalCompletion20 = true;
            var _didIteratorError20 = false;
            var _iteratorError20 = undefined;

            try {
              for (var _iterator20 = this.transitions[Symbol.iterator](), _step20; !(_iteratorNormalCompletion20 = (_step20 = _iterator20.next()).done); _iteratorNormalCompletion20 = true) {
                var t = _step20.value;

                counts[t.from] = t.count + (counts[t.from] || 0);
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

            if (!(id in counts)) {
              return;
            }
            var greaters = 0;
            var uniques = 0;
            for (var key in counts) {
              if (counts.hasOwnProperty(key)) {
                uniques += 1;
                if (key !== id && counts[key] > counts[id]) {
                  greaters += 1;
                }
              }
            }
            if (limit) {
              if (greaters >= limit) {
                return 0.0;
              }
              return (limit - greaters) / limit;
            }
            return (uniques - greaters) / uniques;
          }
        }, {
          key: "rankInboundPercentileForPlaceId",
          value: function rankInboundPercentileForPlaceId(id, limit) {
            var counts = {};
            var _iteratorNormalCompletion21 = true;
            var _didIteratorError21 = false;
            var _iteratorError21 = undefined;

            try {
              for (var _iterator21 = this.transitions[Symbol.iterator](), _step21; !(_iteratorNormalCompletion21 = (_step21 = _iterator21.next()).done); _iteratorNormalCompletion21 = true) {
                var t = _step21.value;

                counts[t.to] = t.count + (counts[t.to] || 0);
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

            if (!(id in counts)) {
              return;
            }
            var greaters = 0;
            var uniques = 0;
            for (var key in counts) {
              if (counts.hasOwnProperty(key)) {
                uniques += 1;
                if (key !== id && counts[key] > counts[id]) {
                  greaters += 1;
                }
              }
            }
            if (limit) {
              if (greaters >= limit) {
                return 0.0;
              }
              return (limit - greaters) / limit;
            }
            return (uniques - greaters) / uniques;
          }
        }, {
          key: "add",
          value: function add(from, to, value, between, created) {
            var customId = Manager.getId(from, to);
            var assoc = {
              id: customId,
              from: from,
              to: to,
              value: value,
              between: between,
              count: 1,
              parentId: this.id,
              created: created,
              lastObserved: created
            };
            var index = this.transitions.findIndex(function (x) {
              return x.id === customId;
            });
            if (index > -1) {
              this.transitions[index].between = Manager.calculateMeanBetween(this.transitions[index], assoc);
              this.transitions[index].count += 1;
              this.transitions[index].value = value;
              this.transitions[index].lastObserved = created;
            } else {
              this.transitions.push(assoc);
            }
          }
        }, {
          key: "merge",
          value: function merge(stateA, stateB) {
            var _this19 = this;

            var merges = [];
            var removals = [];
            // remove self-to-self matches
            var selfSelf = this.transitions.filter(function (value) {
              return (value.from === stateA || value.to === stateA) && (value.from === stateB || value.to === stateB);
            });
            selfSelf.forEach(function (value) {
              var index = _this19.transitions.findIndex(function (x) {
                return value.id === x.id;
              });
              if (index > -1) {
                removals.push(_this19.transitions[index].id);
                _this19.transitions.splice(index, 1);
              }
            });
            // update any left hand merges
            var leftMatch = this.transitions.filter(function (transition) {
              return transition.from === stateB;
            });
            leftMatch.forEach(function (transition) {
              var customId = Manager.getId(stateA, transition.to);
              var check = {
                id: customId,
                from: stateA,
                to: transition.to,
                value: 0,
                between: transition.between,
                count: transition.count,
                parentId: _this19.id,
                created: transition.created,
                lastObserved: transition.lastObserved
              };
              var idx = _this19.transitions.findIndex(function (value) {
                return value.id === customId;
              });
              if (idx > -1) {
                _this19.transitions[idx].between = Manager.calculateMeanBetween(_this19.transitions[idx], check);
                _this19.transitions[idx].count += check.count;
                _this19.transitions[idx].created = Manager.maxDate(check.created, _this19.transitions[idx].created);
                _this19.transitions[idx].lastObserved = Manager.maxDate(check.lastObserved, _this19.transitions[idx].lastObserved);
              } else {
                _this19.transitions.push(check);
              }
              var index = _this19.transitions.findIndex(function (value) {
                return transition.id === value.id;
              });
              if (index > -1) {
                removals.push(_this19.transitions[index].id);
                _this19.transitions.splice(index, 1);
              }
            });
            // update any right hand merges
            var rightMatch = this.transitions.filter(function (transition) {
              return transition.to === stateB;
            });
            rightMatch.forEach(function (transition) {
              var customId = Manager.getId(transition.from, stateA);
              // TODO: This Transition.value should be left nil, or we are duplicating samples.
              // but couldn't make it work without doing this for now
              var check = {
                id: customId,
                from: transition.from,
                to: stateA,
                value: transition.value,
                between: transition.between,
                count: transition.count,
                parentId: _this19.id,
                created: transition.created,
                lastObserved: transition.lastObserved
              };
              var idx = _this19.transitions.findIndex(function (value) {
                return value.id === customId;
              });
              if (idx > -1) {
                _this19.transitions[idx].between = Manager.calculateMeanBetween(_this19.transitions[idx], check);
                _this19.transitions[idx].count += check.count;
                _this19.transitions[idx].created = Manager.maxDate(check.created, _this19.transitions[idx].created);
                _this19.transitions[idx].lastObserved = Manager.maxDate(check.lastObserved, _this19.transitions[idx].lastObserved);
              } else {
                _this19.transitions.push(check);
              }
              var index = _this19.transitions.findIndex(function (value) {
                return transition.id === value.id;
              });
              if (index > -1) {
                merges.push({ updated: _this19.transitions[index].id, removed: check.id });
                _this19.transitions.splice(index, 1);
              }
            });
            // Publish changes
            var _iteratorNormalCompletion22 = true;
            var _didIteratorError22 = false;
            var _iteratorError22 = undefined;

            try {
              for (var _iterator22 = merges[Symbol.iterator](), _step22; !(_iteratorNormalCompletion22 = (_step22 = _iterator22.next()).done); _iteratorNormalCompletion22 = true) {
                var merge = _step22.value;

                pubsub.publishSync("transitions.merge", merge);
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

            var _iteratorNormalCompletion23 = true;
            var _didIteratorError23 = false;
            var _iteratorError23 = undefined;

            try {
              for (var _iterator23 = removals[Symbol.iterator](), _step23; !(_iteratorNormalCompletion23 = (_step23 = _iterator23.next()).done); _iteratorNormalCompletion23 = true) {
                var removed = _step23.value;

                pubsub.publishSync("transitions.remove", removed);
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
          }
        }, {
          key: "remove",
          value: function remove(state) {
            var _this20 = this;

            var removals = [];
            var toRemove = this.transitions.filter(function (value) {
              return value.from === state || value.to === state;
            });
            toRemove.forEach(function (transition) {
              var index = _this20.transitions.findIndex(function (value) {
                return transition.id === value.id;
              });
              if (index > -1) {
                removals.push(_this20.transitions[index].id);
                _this20.transitions.splice(index, 1);
              }
            });
            // Publish changes
            var _iteratorNormalCompletion24 = true;
            var _didIteratorError24 = false;
            var _iteratorError24 = undefined;

            try {
              for (var _iterator24 = removals[Symbol.iterator](), _step24; !(_iteratorNormalCompletion24 = (_step24 = _iterator24.next()).done); _iteratorNormalCompletion24 = true) {
                var removed = _step24.value;

                pubsub.publishSync("transitions.remove", removed);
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
          }
        }, {
          key: "getLatest",
          value: function getLatest() {
            var depth = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 1;

            return this.transitions.slice(0).map(function (transition) {
              transition.created = luxon_1.DateTime.fromISO(transition.created).valueOf();
              return transition;
            }).sort(function (a, b) {
              return b.created - a.created;
            }).slice(0, depth);
          }
        }, {
          key: "toGraph",
          value: function toGraph() {
            var G = new textile_weave_1.DiGraph(new Map([["id", this.id]]));

            var _loop3 = function _loop3(t) {
              var data = new Map(Object.getOwnPropertyNames(t).map(function (key) {
                return [key, t[key]];
              }));
              G.addEdge(t.from, t.to, data);
            };

            var _iteratorNormalCompletion25 = true;
            var _didIteratorError25 = false;
            var _iteratorError25 = undefined;

            try {
              for (var _iterator25 = this.transitions[Symbol.iterator](), _step25; !(_iteratorNormalCompletion25 = (_step25 = _iterator25.next()).done); _iteratorNormalCompletion25 = true) {
                var t = _step25.value;

                _loop3(t);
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

            return G;
          }
        }, {
          key: "centralityMetrics",
          value: function centralityMetrics() {
            var G = this.toGraph();
            var degree = textile_weave_1.Algorithms.degreeCentrality(G);
            // We jack up maxIter here because we don't want to deal with undefined... but maybe too high?
            var eigenvector = textile_weave_1.Algorithms.eigenvectorCentrality(G, "count", 500);
            var result = new Map();
            var _iteratorNormalCompletion26 = true;
            var _didIteratorError26 = false;
            var _iteratorError26 = undefined;

            try {
              for (var _iterator26 = G[Symbol.iterator](), _step26; !(_iteratorNormalCompletion26 = (_step26 = _iterator26.next()).done); _iteratorNormalCompletion26 = true) {
                var node = _step26.value;

                result.set(node, { degree: degree.get(node), eigenvector: eigenvector.get(node) });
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

            return result;
          }
        }]);

        return Manager;
      }();

      exports.Manager = Manager;
    }, { "luxon": 22, "pubsub-js": 24, "textile-weave": 63 }], 63: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var Graph_1 = require("./src/Graph");
      exports.Graph = Graph_1.Graph;
      var DiGraph_1 = require("./src/DiGraph");
      exports.DiGraph = DiGraph_1.DiGraph;
      var Algorithms = require("./src/Algorithms");
      exports.Algorithms = Algorithms;
    }, { "./src/Algorithms": 64, "./src/DiGraph": 65, "./src/Graph": 66 }], 64: [function (require, module, exports) {
      "use strict";

      var _marked = /*#__PURE__*/regeneratorRuntime.mark(permutations),
          _marked2 = /*#__PURE__*/regeneratorRuntime.mark(combinations);

      Object.defineProperty(exports, "__esModule", { value: true });
      var index_1 = require("../index");
      /**
       * Compute the in-degree centrality for nodes.
       * The in-degree centrality for a node v is the fraction of nodes its incoming edges are connected to.
       * @description The degree centrality values are normalized by dividing by the maximum possible degree in a simple
       * graph n-1 where n is the number of nodes in G. For multigraphs or graphs with self loops the maximum degree might
       * be higher than n-1 and values of degree centrality greater than 1 are possible.
       * @param graph A directed graph (DiGraph) instance.
       * * @param direction The type of degree centrality to compute. Can be one of "both" (undirected), "in" or "out".
       * @returns A key/value iterator of nodes with degree centrality as the value.
       */
      function degreeCentrality(graph) {
        var direction = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : "both";

        var scale = 1 / (graph.nodeCount() - 1);
        var x = new Map();
        var degrees = void 0;
        switch (direction) {
          case "in":
            if (graph instanceof index_1.DiGraph) {
              degrees = graph.inDegreeIter();
              break;
            }
          /* falls through */
          case "out":
            if (graph instanceof index_1.DiGraph) {
              degrees = graph.outDegreeIter();
              break;
            }
          /* falls through */
          default:
            degrees = graph.degreeIter();
        }
        var _iteratorNormalCompletion27 = true;
        var _didIteratorError27 = false;
        var _iteratorError27 = undefined;

        try {
          for (var _iterator27 = degrees[Symbol.iterator](), _step27; !(_iteratorNormalCompletion27 = (_step27 = _iterator27.next()).done); _iteratorNormalCompletion27 = true) {
            var _ref13 = _step27.value;

            var _ref14 = _slicedToArray(_ref13, 2);

            var node = _ref14[0];
            var degree = _ref14[1];

            x.set(node, (degree || 0) * scale);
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

        return x;
      }
      exports.degreeCentrality = degreeCentrality;
      /**
       * Compute the eigenvector centrality for the graph.
       * @description Eigenvector centrality computes the centrality for a node based on the centrality of its neighbors.
       * The eigenvector centrality for node i is:
       * Ax = λ,
       * where A is the adjacency matrix of the graph G with eigenvalue λ. By virtue of the Perron–Frobenius theorem, there
       * is a unique and positive solution if λ is the largest eigenvalue associated with the eigenvector of the adjacency
       * matrix A ([2]).
       * @notes The measure was introduced by [1] and is discussed in [2]. The power iteration method is used to compute
       * the eigenvector and convergence is **not** guaranteed. Our method stops after `maxIter` iterations or when the
       * change in the computed vector between two iterations is smaller than an error tolerance of `G.nodeCount() * tol`.
       * This implementation uses (A + I) rather than the adjacency matrix A because it shifts the spectrum to enable
       * discerning the correct eigenvector even for networks with multiple dominant eigenvalues.
       * For directed graphs this is "left" eigenvector centrality which corresponds to the in-edges in the graph. For
       * out-edges eigenvector centralit first reverse the graph with `G.reversed()`.
       * @references
       * [1] Phillip Bonacich. Power and Centrality: A Family of Measures. _American Journal of Sociology_ 92(5):1170–1182,
       * 1986 http://www.leonidzhukov.net/hse/2014/socialnetworks/papers/Bonacich-Centrality.pdf
       * [2] Mark E. J. Newman. _Networks: An Introduction_. Oxford University Press, USA, 2010, pp. 169.
       * @param graph Any graph type that implements the graph interface.
       * @param maxIter (integer) Maximum number of iterations in power method.
       * @param tolerance Error tolerance used to check convergence in power method iteration.
       * @param attr If undefined, all edge weights are considered equal (1). Otherwise holds the name of the edge attribute
       * used as weight.
       * @returns A key/value iterator of nodes with eigenvector centrality as the value.
       */
      function eigenvectorCentrality(graph, attr) {
        var maxIter = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : 100;
        var tolerance = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : 1e-6;

        var x = new Map();
        if (graph.length === 0) {
          return x; // Cannot compute centrality for the null/empty graph
        }
        // Normalize the initial vector so that each entry is in [0, 1].
        var start = 1 / graph.length;
        var _iteratorNormalCompletion28 = true;
        var _didIteratorError28 = false;
        var _iteratorError28 = undefined;

        try {
          for (var _iterator28 = graph[Symbol.iterator](), _step28; !(_iteratorNormalCompletion28 = (_step28 = _iterator28.next()).done); _iteratorNormalCompletion28 = true) {
            var n = _step28.value;

            x.set(n, start);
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

        var nNodes = graph.length;
        var tol = nNodes * tolerance;
        // Make up to maxIter iterations
        for (var i = 0; i < maxIter; i++) {
          var xLast = x;
          // Start with xlast times I to iterate with (A+I)
          x = new Map(xLast);
          // Do the multiplication y^T = x^T A (left eigenvector)
          var _iteratorNormalCompletion29 = true;
          var _didIteratorError29 = false;
          var _iteratorError29 = undefined;

          try {
            for (var _iterator29 = x.keys()[Symbol.iterator](), _step29; !(_iteratorNormalCompletion29 = (_step29 = _iterator29.next()).done); _iteratorNormalCompletion29 = true) {
              var _n2 = _step29.value;

              var node = graph.getNode(_n2);
              if (node !== undefined) {
                var _iteratorNormalCompletion31 = true;
                var _didIteratorError31 = false;
                var _iteratorError31 = undefined;

                try {
                  for (var _iterator31 = node[Symbol.iterator](), _step31; !(_iteratorNormalCompletion31 = (_step31 = _iterator31.next()).done); _iteratorNormalCompletion31 = true) {
                    var _ref17 = _step31.value;

                    var _ref18 = _slicedToArray(_ref17, 2);

                    var nbr = _ref18[0];
                    var data = _ref18[1];

                    var multiplier = (data || new Map()).get(attr) || 1;
                    var neighbor = x.get(nbr);
                    var last = xLast.get(_n2);
                    if (neighbor !== undefined && last !== undefined) {
                      x.set(nbr, neighbor + last * multiplier);
                    }
                  }
                } catch (err) {
                  _didIteratorError31 = true;
                  _iteratorError31 = err;
                } finally {
                  try {
                    if (!_iteratorNormalCompletion31 && _iterator31.return) {
                      _iterator31.return();
                    }
                  } finally {
                    if (_didIteratorError31) {
                      throw _iteratorError31;
                    }
                  }
                }
              }
            }
            // Normalize the vector. The normalization denominator `norm` should never be zero by the Perron-Frobenius
            // theorem. However, in case it is due to numerical error, we assume the norm to be one instead.
          } catch (err) {
            _didIteratorError29 = true;
            _iteratorError29 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion29 && _iterator29.return) {
                _iterator29.return();
              }
            } finally {
              if (_didIteratorError29) {
                throw _iteratorError29;
              }
            }
          }

          var norm = Math.sqrt(Array.from(x.values()).reduce(function (s, v) {
            return Math.pow(v, 2) + s;
          }, 0));
          var error = 0;
          var _iteratorNormalCompletion30 = true;
          var _didIteratorError30 = false;
          var _iteratorError30 = undefined;

          try {
            for (var _iterator30 = x[Symbol.iterator](), _step30; !(_iteratorNormalCompletion30 = (_step30 = _iterator30.next()).done); _iteratorNormalCompletion30 = true) {
              var _ref15 = _step30.value;

              var _ref16 = _slicedToArray(_ref15, 2);

              var _n3 = _ref16[0];
              var v = _ref16[1];

              var adj = v / norm;
              x.set(_n3, adj);
              error += Math.abs(adj - (xLast.get(_n3) || adj));
            }
            // Check for convergence (in the L_1 norm).
          } catch (err) {
            _didIteratorError30 = true;
            _iteratorError30 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion30 && _iterator30.return) {
                _iterator30.return();
              }
            } finally {
              if (_didIteratorError30) {
                throw _iteratorError30;
              }
            }
          }

          if (error < tol) {
            return x;
          }
        }
        // TODO: Should we throw here? Return an empty Map? Returning a half-baked x is probably _not_ right!
        return new Map(); // Power iteration failed to converge in `maxIter` iterations!
      }
      exports.eigenvectorCentrality = eigenvectorCentrality;
      var swap = function swap(array, pos1, pos2) {
        var temp = array[pos1];
        array[pos1] = array[pos2];
        array[pos2] = temp;
      };
      function permutations(array, n) {
        var _iteratorNormalCompletion32, _didIteratorError32, _iteratorError32, _iterator32, _step32, item, i, j;

        return regeneratorRuntime.wrap(function permutations$(_context) {
          while (1) {
            switch (_context.prev = _context.next) {
              case 0:
                // http://dsernst.com/2014/12/14/heaps-permutation-algorithm-in-javascript/
                n = n || array.length; // Set n default to array.length

                if (!(n === 1)) {
                  _context.next = 30;
                  break;
                }

                _iteratorNormalCompletion32 = true;
                _didIteratorError32 = false;
                _iteratorError32 = undefined;
                _context.prev = 5;
                _iterator32 = array[Symbol.iterator]();

              case 7:
                if (_iteratorNormalCompletion32 = (_step32 = _iterator32.next()).done) {
                  _context.next = 14;
                  break;
                }

                item = _step32.value;
                _context.next = 11;
                return [item];

              case 11:
                _iteratorNormalCompletion32 = true;
                _context.next = 7;
                break;

              case 14:
                _context.next = 20;
                break;

              case 16:
                _context.prev = 16;
                _context.t0 = _context["catch"](5);
                _didIteratorError32 = true;
                _iteratorError32 = _context.t0;

              case 20:
                _context.prev = 20;
                _context.prev = 21;

                if (!_iteratorNormalCompletion32 && _iterator32.return) {
                  _iterator32.return();
                }

              case 23:
                _context.prev = 23;

                if (!_didIteratorError32) {
                  _context.next = 26;
                  break;
                }

                throw _iteratorError32;

              case 26:
                return _context.finish(23);

              case 27:
                return _context.finish(20);

              case 28:
                _context.next = 31;
                break;

              case 30:
                for (i = 1; i <= n; i += 1) {
                  permutations(array, n - 1);
                  j = n % 2 ? 1 : i;

                  swap(array, j - 1, n - 1); // -1 to account for javascript zero-indexing
                }

              case 31:
              case "end":
                return _context.stop();
            }
          }
        }, _marked, this, [[5, 16, 20, 28], [21,, 23, 27]]);
      }
      function combinations(array, k) {
        var n, _iteratorNormalCompletion33, _didIteratorError33, _iteratorError33, _iterator33, _step33, item, i, head, tailcombs, _iteratorNormalCompletion34, _didIteratorError34, _iteratorError34, _iterator34, _step34, _item;

        return regeneratorRuntime.wrap(function combinations$(_context2) {
          while (1) {
            switch (_context2.prev = _context2.next) {
              case 0:
                n = k || array.length;

                if (!(n === array.length)) {
                  _context2.next = 6;
                  break;
                }

                _context2.next = 4;
                return array;

              case 4:
                _context2.next = 68;
                break;

              case 6:
                if (!(n === 1)) {
                  _context2.next = 35;
                  break;
                }

                // There is N 1-sized subsets in a N-sized set.
                _iteratorNormalCompletion33 = true;
                _didIteratorError33 = false;
                _iteratorError33 = undefined;
                _context2.prev = 10;
                _iterator33 = array[Symbol.iterator]();

              case 12:
                if (_iteratorNormalCompletion33 = (_step33 = _iterator33.next()).done) {
                  _context2.next = 19;
                  break;
                }

                item = _step33.value;
                _context2.next = 16;
                return [item];

              case 16:
                _iteratorNormalCompletion33 = true;
                _context2.next = 12;
                break;

              case 19:
                _context2.next = 25;
                break;

              case 21:
                _context2.prev = 21;
                _context2.t0 = _context2["catch"](10);
                _didIteratorError33 = true;
                _iteratorError33 = _context2.t0;

              case 25:
                _context2.prev = 25;
                _context2.prev = 26;

                if (!_iteratorNormalCompletion33 && _iterator33.return) {
                  _iterator33.return();
                }

              case 28:
                _context2.prev = 28;

                if (!_didIteratorError33) {
                  _context2.next = 31;
                  break;
                }

                throw _iteratorError33;

              case 31:
                return _context2.finish(28);

              case 32:
                return _context2.finish(25);

              case 33:
                _context2.next = 68;
                break;

              case 35:
                i = 0;

              case 36:
                if (!(i < array.length - n + 1)) {
                  _context2.next = 68;
                  break;
                }

                // head is a list that includes only our current element.
                head = array.slice(i, i + 1);
                // We take smaller combinations from the subsequent elements

                tailcombs = combinations(array.slice(i + 1), n - 1);
                // For each (k-1)-combination we join it with the current and store it to the set of k-combinations.

                _iteratorNormalCompletion34 = true;
                _didIteratorError34 = false;
                _iteratorError34 = undefined;
                _context2.prev = 42;
                _iterator34 = tailcombs[Symbol.iterator]();

              case 44:
                if (_iteratorNormalCompletion34 = (_step34 = _iterator34.next()).done) {
                  _context2.next = 51;
                  break;
                }

                _item = _step34.value;
                _context2.next = 48;
                return head.concat(_item);

              case 48:
                _iteratorNormalCompletion34 = true;
                _context2.next = 44;
                break;

              case 51:
                _context2.next = 57;
                break;

              case 53:
                _context2.prev = 53;
                _context2.t1 = _context2["catch"](42);
                _didIteratorError34 = true;
                _iteratorError34 = _context2.t1;

              case 57:
                _context2.prev = 57;
                _context2.prev = 58;

                if (!_iteratorNormalCompletion34 && _iterator34.return) {
                  _iterator34.return();
                }

              case 60:
                _context2.prev = 60;

                if (!_didIteratorError34) {
                  _context2.next = 63;
                  break;
                }

                throw _iteratorError34;

              case 63:
                return _context2.finish(60);

              case 64:
                return _context2.finish(57);

              case 65:
                i++;
                _context2.next = 36;
                break;

              case 68:
              case "end":
                return _context2.stop();
            }
          }
        }, _marked2, this, [[10, 21, 25, 33], [26,, 28, 32], [42, 53, 57, 65], [58,, 60, 64]]);
      }
      function completeGraph(n, graph) {
        var G = graph !== undefined ? graph : new index_1.Graph();
        G.clear();
        if (n > 1) {
          var edges = G.isDirected ? Array.from(permutations([].concat(_toConsumableArray(Array(n).keys())), 2)) : Array.from(combinations([].concat(_toConsumableArray(Array(n).keys())), 2));
          var _iteratorNormalCompletion35 = true;
          var _didIteratorError35 = false;
          var _iteratorError35 = undefined;

          try {
            for (var _iterator35 = edges[Symbol.iterator](), _step35; !(_iteratorNormalCompletion35 = (_step35 = _iterator35.next()).done); _iteratorNormalCompletion35 = true) {
              var _ref19 = _step35.value;

              var _ref20 = _slicedToArray(_ref19, 2);

              var u = _ref20[0];
              var v = _ref20[1];

              G.addEdge(u, v);
            }
          } catch (err) {
            _didIteratorError35 = true;
            _iteratorError35 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion35 && _iterator35.return) {
                _iterator35.return();
              }
            } finally {
              if (_didIteratorError35) {
                throw _iteratorError35;
              }
            }
          }
        }
        return G;
      }
      exports.completeGraph = completeGraph;
    }, { "../index": 63 }], 65: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var Graph_1 = require("./Graph");

      var DiGraph = function (_Graph_1$Graph) {
        _inherits(DiGraph, _Graph_1$Graph);

        function DiGraph(attrs) {
          _classCallCheck(this, DiGraph);

          /**
           * True if graph is directed, False otherwise.
           */
          var _this21 = _possibleConstructorReturn(this, (DiGraph.__proto__ || Object.getPrototypeOf(DiGraph)).call(this, attrs));

          _this21.isDirected = true;
          _this21.succ = _this21.edge;
          _this21.pred = new Map();
          return _this21;
        }

        _createClass(DiGraph, [{
          key: "addNode",

          /**
           * Add a single node and update node attributes.
           * @param node A node in the graph.
           * @param attrs Object of node attributes. Key/value pairs will update existing data associated with the node.
           */
          value: function addNode(node, attrs) {
            if (!this.edge.has(node)) {
              this.edge.set(node, new Map());
              this.pred.set(node, new Map());
              this.node.set(node, attrs);
            } else {
              // Update attr even if node already exists
              if (attrs !== undefined) {
                this.node.set(node, new Map([].concat(_toConsumableArray(this.node.get(node) || new Map()), _toConsumableArray(attrs))));
              }
            }
          }
          /**
           * Remove a single node.
           * Removes the node and all adjacent edges.
           * @param node A node in the graph. Attempting to remove a non-existent node should silently fail.
           */

        }, {
          key: "removeNode",
          value: function removeNode(node) {
            var _this22 = this;

            if (this.node.delete(node)) {
              var nbrs = this.edge.get(node);
              if (nbrs !== undefined) {
                // Remove all edges n-u in digraph
                nbrs.forEach(function (_, u) {
                  var conn = _this22.pred.get(u);
                  if (conn !== undefined) {
                    conn.delete(node);
                  }
                }, this);
                // Remove node from succ
                this.edge.delete(node);
              }
              nbrs = this.pred.get(node);
              if (nbrs !== undefined) {
                // Remove all edges n-u in digraph
                nbrs.forEach(function (_, u) {
                  var conn = _this22.edge.get(u);
                  if (conn !== undefined) {
                    conn.delete(node);
                  }
                }, this);
                // Remove node from pred
                this.pred.delete(node);
              }
            }
          }
          /**
           * Add an edge between u and v.
           *
           * The nodes u and v will be automatically added if they are not already in the graph.
           * Edge attributes can be specified by providing a object with key/value pairs as the third argument.
           * @param u A node in (or to be added to) the graph.
           * @param v A node in (or to be added to) the graph.
           * @param attrs Object of edge attributes. Key/value pairs will update existing data associated with the edge.
           */

        }, {
          key: "addEdge",
          value: function addEdge(u, v, attrs) {
            // add nodes
            if (!this.edge.has(u)) {
              this.edge.set(u, new Map());
              this.pred.set(u, new Map());
              this.node.set(u, new Map());
            }
            if (!this.edge.has(v)) {
              this.edge.set(v, new Map());
              this.pred.set(v, new Map());
              this.node.set(v, new Map());
            }
            // Add the edge
            var source = this.edge.get(u);
            if (source !== undefined) {
              var data = source.get(v) || new Map();
              if (attrs !== undefined) {
                data = new Map([].concat(_toConsumableArray(data), _toConsumableArray(attrs)));
              }
              source.set(v, data);
              var target = this.pred.get(v);
              if (target !== undefined) {
                target.set(u, data);
              }
            }
          }
          /**
           * Remove the edge between u and v.
           * Missing edges are silently ignored.
           * @param u A node in the graph.
           * @param v A node in the graph.
           */

        }, {
          key: "removeEdge",
          value: function removeEdge(u, v) {
            var node = this.edge.get(u);
            if (node !== undefined && node.delete(v)) {
              var vnode = this.pred.get(v);
              if (vnode !== undefined) {
                vnode.delete(u);
              }
            }
          }
          /**
           * Return True if node u has successor v.
           * This is true if graph has the edge u->v.
           * @param u A node in the graph.
           * @param v A node in the graph.
           * @return True if node u has successor v.
           */

        }, {
          key: "hasSuccessor",
          value: function hasSuccessor(u, v) {
            var edge = this.edge.get(u);
            return this.edge.has(u) && edge !== undefined && edge.has(v);
          }
          /**
           * Return True if node u has predecessor v.
           * This is true if graph has the edge u<-v.
           * @param u A node in the graph.
           * @param v A node in the graph.
           * @return True if node u has predecessor v.
           */

        }, {
          key: "hasPredecessor",
          value: function hasPredecessor(u, v) {
            var edge = this.pred.get(u);
            return this.pred.has(u) && edge !== undefined && edge.has(v);
          }
          /**
           * Return an iterator over successor nodes of a node.
           * `neighbors()` and `successors()` are the same.
           * @param node A node in the graph.
           * @return Iterator over successor nodes of input node.
           */

        }, {
          key: "successors",
          value: function successors(node) {
            var nbrs = this.edge.get(node);
            if (nbrs !== undefined) {
              return nbrs.keys();
            }
            return undefined;
          }
          /**
           * Return an iterator over predecessor nodes of a node.
           * @param node A node in the graph.
           * @return Iterator over predecessor nodes of input node.
           */

        }, {
          key: "predecessors",
          value: function predecessors(node) {
            var nbrs = this.pred.get(node);
            if (nbrs !== undefined) {
              return nbrs.keys();
            }
            return undefined;
          }
          /**
           * Return an iterator over all neighbors of node.
           * You could also iterate over the adjacency map instead:
           * ```
           * Array.from(G.get(0).keys())
           * ```
           * @alias successors
           * @param node A node in the graph.
           * @returns An iterator over all nodes that are adjacent to node.
           */

        }, {
          key: "neighbors",
          value: function neighbors(node) {
            return this.successors(node);
          }
          /**
           * Return an iterator over the edges in the graph.
           * @returns An iterator over all edge tuples (node pairs and data object (u, v, d)) in the graph.
           */

        }, {
          key: "edges",
          value: /*#__PURE__*/regeneratorRuntime.mark(function edges() {
            for (var _len7 = arguments.length, nodes = Array(_len7), _key7 = 0; _key7 < _len7; _key7++) {
              nodes[_key7] = arguments[_key7];
            }

            var _iteratorNormalCompletion36, _didIteratorError36, _iteratorError36, _iterator36, _step36, node, nbrs, _iteratorNormalCompletion37, _didIteratorError37, _iteratorError37, _iterator37, _step37, _ref21, _ref22, nbr, data;

            return regeneratorRuntime.wrap(function edges$(_context3) {
              while (1) {
                switch (_context3.prev = _context3.next) {
                  case 0:
                    _iteratorNormalCompletion36 = true;
                    _didIteratorError36 = false;
                    _iteratorError36 = undefined;
                    _context3.prev = 3;
                    _iterator36 = (nodes.length > 0 ? nodes : this.edge.keys())[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion36 = (_step36 = _iterator36.next()).done) {
                      _context3.next = 41;
                      break;
                    }

                    node = _step36.value;
                    nbrs = this.edge.get(node);

                    if (!(nbrs !== undefined)) {
                      _context3.next = 38;
                      break;
                    }

                    _iteratorNormalCompletion37 = true;
                    _didIteratorError37 = false;
                    _iteratorError37 = undefined;
                    _context3.prev = 12;
                    _iterator37 = nbrs[Symbol.iterator]();

                  case 14:
                    if (_iteratorNormalCompletion37 = (_step37 = _iterator37.next()).done) {
                      _context3.next = 24;
                      break;
                    }

                    _ref21 = _step37.value;
                    _ref22 = _slicedToArray(_ref21, 2);
                    nbr = _ref22[0];
                    data = _ref22[1];
                    _context3.next = 21;
                    return [node, nbr, data];

                  case 21:
                    _iteratorNormalCompletion37 = true;
                    _context3.next = 14;
                    break;

                  case 24:
                    _context3.next = 30;
                    break;

                  case 26:
                    _context3.prev = 26;
                    _context3.t0 = _context3["catch"](12);
                    _didIteratorError37 = true;
                    _iteratorError37 = _context3.t0;

                  case 30:
                    _context3.prev = 30;
                    _context3.prev = 31;

                    if (!_iteratorNormalCompletion37 && _iterator37.return) {
                      _iterator37.return();
                    }

                  case 33:
                    _context3.prev = 33;

                    if (!_didIteratorError37) {
                      _context3.next = 36;
                      break;
                    }

                    throw _iteratorError37;

                  case 36:
                    return _context3.finish(33);

                  case 37:
                    return _context3.finish(30);

                  case 38:
                    _iteratorNormalCompletion36 = true;
                    _context3.next = 5;
                    break;

                  case 41:
                    _context3.next = 47;
                    break;

                  case 43:
                    _context3.prev = 43;
                    _context3.t1 = _context3["catch"](3);
                    _didIteratorError36 = true;
                    _iteratorError36 = _context3.t1;

                  case 47:
                    _context3.prev = 47;
                    _context3.prev = 48;

                    if (!_iteratorNormalCompletion36 && _iterator36.return) {
                      _iterator36.return();
                    }

                  case 50:
                    _context3.prev = 50;

                    if (!_didIteratorError36) {
                      _context3.next = 53;
                      break;
                    }

                    throw _iteratorError36;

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
          /**
           * Return an iterator over all outgoing edges in the graph.
           * @alias edges
           * @returns An iterator over all outgoing edge tuples (node pairs and data object (u, v, d)) in the graph.
           */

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
          /**
           * Return an iterator over the incoming edges.
           * @returns An iterator over all incoming edge tuples (node pairs and data object (u, v, d)) in the graph.
           */

        }, {
          key: "inEdges",
          value: /*#__PURE__*/regeneratorRuntime.mark(function inEdges() {
            for (var _len8 = arguments.length, nodes = Array(_len8), _key8 = 0; _key8 < _len8; _key8++) {
              nodes[_key8] = arguments[_key8];
            }

            var _iteratorNormalCompletion38, _didIteratorError38, _iteratorError38, _iterator38, _step38, node, nbrs, _iteratorNormalCompletion39, _didIteratorError39, _iteratorError39, _iterator39, _step39, _ref23, _ref24, nbr, data;

            return regeneratorRuntime.wrap(function inEdges$(_context5) {
              while (1) {
                switch (_context5.prev = _context5.next) {
                  case 0:
                    _iteratorNormalCompletion38 = true;
                    _didIteratorError38 = false;
                    _iteratorError38 = undefined;
                    _context5.prev = 3;
                    _iterator38 = (nodes.length > 0 ? nodes : this.pred.keys())[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion38 = (_step38 = _iterator38.next()).done) {
                      _context5.next = 41;
                      break;
                    }

                    node = _step38.value;
                    nbrs = this.pred.get(node);

                    if (!(nbrs !== undefined)) {
                      _context5.next = 38;
                      break;
                    }

                    _iteratorNormalCompletion39 = true;
                    _didIteratorError39 = false;
                    _iteratorError39 = undefined;
                    _context5.prev = 12;
                    _iterator39 = nbrs[Symbol.iterator]();

                  case 14:
                    if (_iteratorNormalCompletion39 = (_step39 = _iterator39.next()).done) {
                      _context5.next = 24;
                      break;
                    }

                    _ref23 = _step39.value;
                    _ref24 = _slicedToArray(_ref23, 2);
                    nbr = _ref24[0];
                    data = _ref24[1];
                    _context5.next = 21;
                    return [node, nbr, data];

                  case 21:
                    _iteratorNormalCompletion39 = true;
                    _context5.next = 14;
                    break;

                  case 24:
                    _context5.next = 30;
                    break;

                  case 26:
                    _context5.prev = 26;
                    _context5.t0 = _context5["catch"](12);
                    _didIteratorError39 = true;
                    _iteratorError39 = _context5.t0;

                  case 30:
                    _context5.prev = 30;
                    _context5.prev = 31;

                    if (!_iteratorNormalCompletion39 && _iterator39.return) {
                      _iterator39.return();
                    }

                  case 33:
                    _context5.prev = 33;

                    if (!_didIteratorError39) {
                      _context5.next = 36;
                      break;
                    }

                    throw _iteratorError39;

                  case 36:
                    return _context5.finish(33);

                  case 37:
                    return _context5.finish(30);

                  case 38:
                    _iteratorNormalCompletion38 = true;
                    _context5.next = 5;
                    break;

                  case 41:
                    _context5.next = 47;
                    break;

                  case 43:
                    _context5.prev = 43;
                    _context5.t1 = _context5["catch"](3);
                    _didIteratorError38 = true;
                    _iteratorError38 = _context5.t1;

                  case 47:
                    _context5.prev = 47;
                    _context5.prev = 48;

                    if (!_iteratorNormalCompletion38 && _iterator38.return) {
                      _iterator38.return();
                    }

                  case 50:
                    _context5.prev = 50;

                    if (!_didIteratorError38) {
                      _context5.next = 53;
                      break;
                    }

                    throw _iteratorError38;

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
          /**
           * Return the degree of a single node.
           * @param node A node in the graph.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns The node degree is the number of edges adjacent to that node.
           */

        }, {
          key: "degree",
          value: function degree(node, attr) {
            var outDegree = this.outDegree(node, attr);
            var inDegree = this.inDegree(node, attr);
            if (outDegree !== undefined && inDegree !== undefined) {
              return outDegree + inDegree;
            }
            return undefined;
          }
          /**
           * Return an iterator of (node, degree) tuples.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns An iterator of (node, degree) tuples.
           */

        }, {
          key: "degreeIter",
          value: /*#__PURE__*/regeneratorRuntime.mark(function degreeIter(attr) {
            var _iteratorNormalCompletion40, _didIteratorError40, _iteratorError40, _iterator40, _step40, node, outDegree, inDegree, sum;

            return regeneratorRuntime.wrap(function degreeIter$(_context6) {
              while (1) {
                switch (_context6.prev = _context6.next) {
                  case 0:
                    _iteratorNormalCompletion40 = true;
                    _didIteratorError40 = false;
                    _iteratorError40 = undefined;
                    _context6.prev = 3;
                    _iterator40 = this.succ.keys()[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion40 = (_step40 = _iterator40.next()).done) {
                      _context6.next = 16;
                      break;
                    }

                    node = _step40.value;
                    outDegree = this.outDegree(node, attr);
                    inDegree = this.inDegree(node, attr);
                    sum = void 0;

                    if (outDegree !== undefined && inDegree !== undefined) {
                      sum = outDegree + inDegree;
                    }
                    _context6.next = 13;
                    return [node, sum];

                  case 13:
                    _iteratorNormalCompletion40 = true;
                    _context6.next = 5;
                    break;

                  case 16:
                    _context6.next = 22;
                    break;

                  case 18:
                    _context6.prev = 18;
                    _context6.t0 = _context6["catch"](3);
                    _didIteratorError40 = true;
                    _iteratorError40 = _context6.t0;

                  case 22:
                    _context6.prev = 22;
                    _context6.prev = 23;

                    if (!_iteratorNormalCompletion40 && _iterator40.return) {
                      _iterator40.return();
                    }

                  case 25:
                    _context6.prev = 25;

                    if (!_didIteratorError40) {
                      _context6.next = 28;
                      break;
                    }

                    throw _iteratorError40;

                  case 28:
                    return _context6.finish(25);

                  case 29:
                    return _context6.finish(22);

                  case 30:
                  case "end":
                    return _context6.stop();
                }
              }
            }, degreeIter, this, [[3, 18, 22, 30], [23,, 25, 29]]);
          })
          /**
           * Return the in-degree of a single node.
           * @param node A node in the graph.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns The node in-degree is the sum of edges incoming to that node.
           */

        }, {
          key: "inDegree",
          value: function inDegree(node, attr) {
            var nbrs = this.pred.get(node);
            if (nbrs !== undefined) {
              if (attr === undefined) {
                return nbrs.size;
              } else {
                var sum = 0;
                nbrs.forEach(function (data) {
                  var weight = data !== undefined ? data.get(attr) : undefined;
                  sum += +(weight !== undefined ? weight : 1);
                });
                return sum;
              }
            }
            return undefined;
          }
          /**
           * Return the out-degree of a single node.
           * @param node A node in the graph.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns The node out-degree is the sum of edges outgoing from that node.
           */

        }, {
          key: "outDegree",
          value: function outDegree(node, attr) {
            var nbrs = this.succ.get(node);
            if (nbrs !== undefined) {
              if (attr === undefined) {
                return nbrs.size;
              } else {
                var sum = 0;
                nbrs.forEach(function (data) {
                  var weight = data !== undefined ? data.get(attr) : undefined;
                  sum += +(weight !== undefined ? weight : 1);
                });
                return sum;
              }
            }
            return undefined;
          }
          /**
           * Return an iterator of (node, in-degree) tuples.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns An iterator of (node, in-degree) tuples.
           */

        }, {
          key: "inDegreeIter",
          value: /*#__PURE__*/regeneratorRuntime.mark(function inDegreeIter(attr) {
            var _iteratorNormalCompletion41, _didIteratorError41, _iteratorError41, _iterator41, _step41, _ref25, _ref26, node;

            return regeneratorRuntime.wrap(function inDegreeIter$(_context7) {
              while (1) {
                switch (_context7.prev = _context7.next) {
                  case 0:
                    _iteratorNormalCompletion41 = true;
                    _didIteratorError41 = false;
                    _iteratorError41 = undefined;
                    _context7.prev = 3;
                    _iterator41 = this.nodes()[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion41 = (_step41 = _iterator41.next()).done) {
                      _context7.next = 14;
                      break;
                    }

                    _ref25 = _step41.value;
                    _ref26 = _slicedToArray(_ref25, 1);
                    node = _ref26[0];
                    _context7.next = 11;
                    return [node, this.inDegree(node, attr)];

                  case 11:
                    _iteratorNormalCompletion41 = true;
                    _context7.next = 5;
                    break;

                  case 14:
                    _context7.next = 20;
                    break;

                  case 16:
                    _context7.prev = 16;
                    _context7.t0 = _context7["catch"](3);
                    _didIteratorError41 = true;
                    _iteratorError41 = _context7.t0;

                  case 20:
                    _context7.prev = 20;
                    _context7.prev = 21;

                    if (!_iteratorNormalCompletion41 && _iterator41.return) {
                      _iterator41.return();
                    }

                  case 23:
                    _context7.prev = 23;

                    if (!_didIteratorError41) {
                      _context7.next = 26;
                      break;
                    }

                    throw _iteratorError41;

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
          /**
           * Return an iterator of (node, in-degree) tuples.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns An iterator of (node, in-degree) tuples.
           */

        }, {
          key: "outDegreeIter",
          value: /*#__PURE__*/regeneratorRuntime.mark(function outDegreeIter(attr) {
            var _iteratorNormalCompletion42, _didIteratorError42, _iteratorError42, _iterator42, _step42, _ref27, _ref28, node;

            return regeneratorRuntime.wrap(function outDegreeIter$(_context8) {
              while (1) {
                switch (_context8.prev = _context8.next) {
                  case 0:
                    _iteratorNormalCompletion42 = true;
                    _didIteratorError42 = false;
                    _iteratorError42 = undefined;
                    _context8.prev = 3;
                    _iterator42 = this.nodes()[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion42 = (_step42 = _iterator42.next()).done) {
                      _context8.next = 14;
                      break;
                    }

                    _ref27 = _step42.value;
                    _ref28 = _slicedToArray(_ref27, 1);
                    node = _ref28[0];
                    _context8.next = 11;
                    return [node, this.outDegree(node, attr)];

                  case 11:
                    _iteratorNormalCompletion42 = true;
                    _context8.next = 5;
                    break;

                  case 14:
                    _context8.next = 20;
                    break;

                  case 16:
                    _context8.prev = 16;
                    _context8.t0 = _context8["catch"](3);
                    _didIteratorError42 = true;
                    _iteratorError42 = _context8.t0;

                  case 20:
                    _context8.prev = 20;
                    _context8.prev = 21;

                    if (!_iteratorNormalCompletion42 && _iterator42.return) {
                      _iterator42.return();
                    }

                  case 23:
                    _context8.prev = 23;

                    if (!_didIteratorError42) {
                      _context8.next = 26;
                      break;
                    }

                    throw _iteratorError42;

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
          /**
           * Remove all nodes and edges from the graph.
           * This also removes all graph, node, and edge attributes.
           */

        }, {
          key: "clear",
          value: function clear() {
            _get(DiGraph.prototype.__proto__ || Object.getPrototypeOf(DiGraph.prototype), "clear", this).call(this);
            this.pred.clear();
          }
          /**
           * Return the reverse of the graph.
           *
           * The reverse is a graph with the same nodes and edges but with the directions of the edges reversed.
           * @returns A copy of the graph with edges reversed.
           */

        }, {
          key: "reversed",
          value: function reversed() {
            var H = new DiGraph();
            var _iteratorNormalCompletion43 = true;
            var _didIteratorError43 = false;
            var _iteratorError43 = undefined;

            try {
              for (var _iterator43 = this.nodes()[Symbol.iterator](), _step43; !(_iteratorNormalCompletion43 = (_step43 = _iterator43.next()).done); _iteratorNormalCompletion43 = true) {
                var _ref29 = _step43.value;

                var _ref30 = _slicedToArray(_ref29, 2);

                var node = _ref30[0];
                var attr = _ref30[1];

                H.addNode(node, attr);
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

            var _iteratorNormalCompletion44 = true;
            var _didIteratorError44 = false;
            var _iteratorError44 = undefined;

            try {
              for (var _iterator44 = this.edges()[Symbol.iterator](), _step44; !(_iteratorNormalCompletion44 = (_step44 = _iterator44.next()).done); _iteratorNormalCompletion44 = true) {
                var _ref31 = _step44.value;

                var _ref32 = _slicedToArray(_ref31, 3);

                var u = _ref32[0];
                var v = _ref32[1];
                var _attr = _ref32[2];

                H.addEdge(v, u, _attr !== undefined ? new Map(_attr) : undefined);
              }
            } catch (err) {
              _didIteratorError44 = true;
              _iteratorError44 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion44 && _iterator44.return) {
                  _iterator44.return();
                }
              } finally {
                if (_didIteratorError44) {
                  throw _iteratorError44;
                }
              }
            }

            H.graph = this.graph !== undefined ? new Map(this.graph) : undefined;
            H.node = new Map(this.node);
            return H;
          }
        }], [{
          key: "fromEdges",
          value: function fromEdges(edgeList, attrs) {
            var result = new DiGraph(attrs);
            var _iteratorNormalCompletion45 = true;
            var _didIteratorError45 = false;
            var _iteratorError45 = undefined;

            try {
              for (var _iterator45 = edgeList[Symbol.iterator](), _step45; !(_iteratorNormalCompletion45 = (_step45 = _iterator45.next()).done); _iteratorNormalCompletion45 = true) {
                var _ref33 = _step45.value;

                var _ref34 = _slicedToArray(_ref33, 3);

                var u = _ref34[0];
                var v = _ref34[1];
                var attr = _ref34[2];

                result.addEdge(u, v, attr);
              }
            } catch (err) {
              _didIteratorError45 = true;
              _iteratorError45 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion45 && _iterator45.return) {
                  _iterator45.return();
                }
              } finally {
                if (_didIteratorError45) {
                  throw _iteratorError45;
                }
              }
            }

            return result;
          }
        }, {
          key: "fromNeighbors",
          value: function fromNeighbors(neighborsMap, attrs) {
            var result = new DiGraph(attrs);
            neighborsMap.forEach(function (nbrs, node) {
              nbrs.forEach(function (nbr) {
                return result.addEdge(node, nbr);
              });
            });
            return result;
          }
        }]);

        return DiGraph;
      }(Graph_1.Graph);

      exports.DiGraph = DiGraph;
    }, { "./Graph": 66 }], 66: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var ts_deepcopy_1 = require("ts-deepcopy");

      var Graph = function () {
        function Graph(attrs) {
          _classCallCheck(this, Graph);

          /**
           * True if graph is directed, False otherwise.
           */
          this.isDirected = false;
          this.graph = attrs;
          this.node = new Map();
          this.edge = new Map();
        }

        _createClass(Graph, [{
          key: "getNode",

          /**
           * Return a Map of neighbors of a node.
           * @param node A node in the graph.
           * @returns The adjacency dictionary for nodes connected to node or undefined if node is not in the graph.
           */
          value: function getNode(node) {
            return this.edge.get(node);
          }
          /**
           * Add a single node and update node attributes.
           * @param node A node in the graph.
           * @param attrs Object of node attributes. Key/value pairs will update existing data associated with the node.
           */

        }, {
          key: "addNode",
          value: function addNode(node, attrs) {
            if (!this.node.has(node)) {
              this.edge.set(node, new Map());
              this.node.set(node, attrs);
            } else {
              // Update attr even if node already exists
              if (attrs !== undefined) {
                this.node.set(node, new Map([].concat(_toConsumableArray(this.node.get(node) || new Map()), _toConsumableArray(attrs))));
              }
            }
          }
          /**
           * Remove a single node.
           * Removes the node and all adjacent edges.
           * @param node A node in the graph. Attempting to remove a non-existent node should silently fail.
           */

        }, {
          key: "removeNode",
          value: function removeNode(node) {
            if (this.node.delete(node)) {
              // Remove all edges n<->u for all u in graph
              var _edges = this.edge.get(node);
              if (_edges !== undefined) {
                var _iteratorNormalCompletion46 = true;
                var _didIteratorError46 = false;
                var _iteratorError46 = undefined;

                try {
                  for (var _iterator46 = _edges.keys()[Symbol.iterator](), _step46; !(_iteratorNormalCompletion46 = (_step46 = _iterator46.next()).done); _iteratorNormalCompletion46 = true) {
                    var n = _step46.value;

                    var edge = this.edge.get(n);
                    if (edge !== undefined) {
                      edge.delete(node);
                    }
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
              }
              // Now remove node
              this.edge.delete(node);
            }
          }
          /**
           * Remove multiple nodes.
           * @param nodes An array of nodes in the graph. If a node is not in the graph it is silently ignored.
           */

        }, {
          key: "removeNodes",
          value: function removeNodes(nodes) {
            nodes.forEach(this.removeNode, this);
          }
          /**
           * Return an iterator over the nodes.
           * If node data is not required, it is simpler and equivalent to use the graph's default iterator:
           * `Array.from(G)` or `for (const node of G)`.
           * @returns An iterator over all nodes (and their data) in the graph.
           */

        }, {
          key: "nodes",
          value: function nodes() {
            return this.node.entries();
          }
          /**
           * A graph is an iterable over its nodes (without data).
           * @returns An iterator over the graph's nodes.
           */

        }, {
          key: Symbol.iterator,
          value: function value() {
            return this.node.keys();
          }
          /**
           * Return the number of nodes in the graph.
           * @returns The number of nodes in the graph.
           */

        }, {
          key: "nodeCount",
          value: function nodeCount() {
            return this.node.size;
          }
          /**
           * Return true if the graph contains the node.
           * @param node A node in the graph.
           * @returns True if node is in the graph, False otherwise.
           */

        }, {
          key: "hasNode",
          value: function hasNode(node) {
            return this.node.has(node);
          }
          /**
           * Return the attribute object associated with edge (u, v).
           * @param u A node in the graph.
           * @param v A node in the graph.
           * @returns The edge attribute object. If the edge has no attributes, the result is undefined.
           */

        }, {
          key: "getEdge",
          value: function getEdge(u, v) {
            var neighbors = this.edge.get(u);
            if (neighbors !== undefined) {
              var data = neighbors.get(v);
              if (data !== undefined) {
                return data;
              }
            }
            return undefined;
          }
          /**
           * Add an edge between u and v.
           *
           * The nodes u and v will be automatically added if they are not already in the graph.
           * Edge attributes can be specified by providing a object with key/value pairs as the third argument.
           * @param u A node in (or to be added to) the graph.
           * @param v A node in (or to be added to) the graph.
           * @param attrs Object of edge attributes. Key/value pairs will update existing data associated with the edge.
           */

        }, {
          key: "addEdge",
          value: function addEdge(u, v, attrs) {
            // add nodes
            if (!this.node.has(u)) {
              this.edge.set(u, new Map());
              this.node.set(u, new Map());
            }
            if (!this.node.has(v)) {
              this.edge.set(v, new Map());
              this.node.set(v, new Map());
            }
            // Add the edge
            var source = this.edge.get(u);
            if (source !== undefined) {
              var data = source.get(v) || new Map();
              if (attrs !== undefined) {
                data = new Map([].concat(_toConsumableArray(data), _toConsumableArray(attrs)));
              }
              source.set(v, data);
              var target = this.edge.get(v);
              if (target !== undefined) {
                target.set(u, data);
              }
            }
          }
          /**
           * Remove the edge between u and v.
           * Missing edges are silently ignored.
           * @param u A node in the graph.
           * @param v A node in the graph.
           */

        }, {
          key: "removeEdge",
          value: function removeEdge(u, v) {
            var node = this.edge.get(u);
            if (node !== undefined && node.has(v)) {
              node.delete(v);
              // Self-loop needs only one entry removed
              var vnode = this.edge.get(v);
              if (vnode !== undefined && vnode !== node) {
                vnode.delete(u);
              }
            }
          }
          /**
           * Remove multiple nodes.
           * @param {[]} edges An array of edges (i.e., node (u, v) two-tuples) in the graph. Will fail silently if an edge is
           * not in the graph.
           */

        }, {
          key: "removeEdges",
          value: function removeEdges(edges) {
            var _this23 = this;

            edges.forEach(function (pair) {
              return _this23.removeEdge(pair[0], pair[1]);
            }, this);
          }
          /**
           * Return an iterator over the edges.
           * @returns An iterator over all edge tuples (node pairs and data object (u, v, d)) in the graph.
           */

        }, {
          key: "edges",
          value: /*#__PURE__*/regeneratorRuntime.mark(function edges() {
            for (var _len9 = arguments.length, nodes = Array(_len9), _key9 = 0; _key9 < _len9; _key9++) {
              nodes[_key9] = arguments[_key9];
            }

            var seen, _iteratorNormalCompletion47, _didIteratorError47, _iteratorError47, _iterator47, _step47, node, nbrs, _iteratorNormalCompletion48, _didIteratorError48, _iteratorError48, _iterator48, _step48, _ref35, _ref36, nbr, data;

            return regeneratorRuntime.wrap(function edges$(_context9) {
              while (1) {
                switch (_context9.prev = _context9.next) {
                  case 0:
                    // Helper dict to keep track of multiply stored edges
                    seen = new Set();
                    _iteratorNormalCompletion47 = true;
                    _didIteratorError47 = false;
                    _iteratorError47 = undefined;
                    _context9.prev = 4;
                    _iterator47 = (nodes.length > 0 ? nodes : this.edge.keys())[Symbol.iterator]();

                  case 6:
                    if (_iteratorNormalCompletion47 = (_step47 = _iterator47.next()).done) {
                      _context9.next = 44;
                      break;
                    }

                    node = _step47.value;
                    nbrs = this.edge.get(node);

                    if (!(nbrs !== undefined)) {
                      _context9.next = 41;
                      break;
                    }

                    _iteratorNormalCompletion48 = true;
                    _didIteratorError48 = false;
                    _iteratorError48 = undefined;
                    _context9.prev = 13;
                    _iterator48 = nbrs[Symbol.iterator]();

                  case 15:
                    if (_iteratorNormalCompletion48 = (_step48 = _iterator48.next()).done) {
                      _context9.next = 26;
                      break;
                    }

                    _ref35 = _step48.value;
                    _ref36 = _slicedToArray(_ref35, 2);
                    nbr = _ref36[0];
                    data = _ref36[1];

                    if (seen.has(nbr)) {
                      _context9.next = 23;
                      break;
                    }

                    _context9.next = 23;
                    return [node, nbr, data];

                  case 23:
                    _iteratorNormalCompletion48 = true;
                    _context9.next = 15;
                    break;

                  case 26:
                    _context9.next = 32;
                    break;

                  case 28:
                    _context9.prev = 28;
                    _context9.t0 = _context9["catch"](13);
                    _didIteratorError48 = true;
                    _iteratorError48 = _context9.t0;

                  case 32:
                    _context9.prev = 32;
                    _context9.prev = 33;

                    if (!_iteratorNormalCompletion48 && _iterator48.return) {
                      _iterator48.return();
                    }

                  case 35:
                    _context9.prev = 35;

                    if (!_didIteratorError48) {
                      _context9.next = 38;
                      break;
                    }

                    throw _iteratorError48;

                  case 38:
                    return _context9.finish(35);

                  case 39:
                    return _context9.finish(32);

                  case 40:
                    seen.add(node);

                  case 41:
                    _iteratorNormalCompletion47 = true;
                    _context9.next = 6;
                    break;

                  case 44:
                    _context9.next = 50;
                    break;

                  case 46:
                    _context9.prev = 46;
                    _context9.t1 = _context9["catch"](4);
                    _didIteratorError47 = true;
                    _iteratorError47 = _context9.t1;

                  case 50:
                    _context9.prev = 50;
                    _context9.prev = 51;

                    if (!_iteratorNormalCompletion47 && _iterator47.return) {
                      _iterator47.return();
                    }

                  case 53:
                    _context9.prev = 53;

                    if (!_didIteratorError47) {
                      _context9.next = 56;
                      break;
                    }

                    throw _iteratorError47;

                  case 56:
                    return _context9.finish(53);

                  case 57:
                    return _context9.finish(50);

                  case 58:
                  case "end":
                    return _context9.stop();
                }
              }
            }, edges, this, [[4, 46, 50, 58], [13, 28, 32, 40], [33,, 35, 39], [51,, 53, 57]]);
          })
          /**
           * Return the number of edges in the graph.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns The number of edges or sum of edge weights in the graph.
           */

        }, {
          key: "edgeCount",
          value: function edgeCount(attr) {
            var s = 0;
            var _iteratorNormalCompletion49 = true;
            var _didIteratorError49 = false;
            var _iteratorError49 = undefined;

            try {
              for (var _iterator49 = this.degreeIter(attr)[Symbol.iterator](), _step49; !(_iteratorNormalCompletion49 = (_step49 = _iterator49.next()).done); _iteratorNormalCompletion49 = true) {
                var _ref37 = _step49.value;

                var _ref38 = _slicedToArray(_ref37, 2);

                var degree = _ref38[1];

                s += degree || 0;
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

            s = s / 2;
            if (attr === undefined) {
              return Math.floor(s);
            } else {
              return s;
            }
          }
          /**
           * Return True if the edge (u, v) is in the graph.
           * @param u A node in the graph.
           * @param v A node in the graph.
           * @returns {boolean} True if edge is in the graph, False otherwise.
           */

        }, {
          key: "hasEdge",
          value: function hasEdge(u, v) {
            var node = this.edge.get(u);
            return node !== undefined && node.has(v);
          }
          /**
           * Return an iterator over all neighbors of node.
           * You could also iterate over the adjacency map instead:
           * ```
           * Array.from(G.get(0).keys())
           * ```
           * @param node A node in the graph.
           * @returns An iterator over all nodes that are adjacent to node.
           */

        }, {
          key: "neighbors",
          value: function neighbors(node) {
            var n = this.edge.get(node);
            if (n !== undefined) {
              return n.keys();
            }
            return undefined;
          }
          /**
           * Return an iterator of (node, adjacency map) tuples for all nodes.
           * For directed graphs, only outgoing adjacencies should be included.
           * ```
           * Array.from(G.edgeacency());
           * // [
           * //   [0, Map {1: {}}],
           * //   [1, Map {0: {}, 2: {}}],
           * //   [2, Map {1: {}, 3: {}}],
           * //   [3, Map {2: {}]]
           * // ]
           * ```
           * @returns An iterator of (node, adjacency map) tuples for all nodes in the graph.
           */

        }, {
          key: "adjacency",
          value: function adjacency() {
            return this.edge.entries();
          }
          /**
           * Return the degree of a single node.
           * @param node A node in the graph.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns The node degree is the number of edges adjacent to that node.
           */

        }, {
          key: "degree",
          value: function degree(node, attr) {
            var nbrs = this.edge.get(node);
            if (nbrs !== undefined) {
              if (attr === undefined) {
                return nbrs.size + +nbrs.has(node);
              } else {
                var sum = 0;
                nbrs.forEach(function (data) {
                  var weight = data !== undefined ? data.get(attr) : undefined;
                  sum += +(weight !== undefined ? weight : 1);
                });
                if (nbrs.has(node)) {
                  var attribute = nbrs.get(node)[attr];
                  var weight = typeof attribute === "number" ? attribute : 0;
                  sum += +(weight !== undefined ? weight : 1);
                }
                return sum;
              }
            }
            return undefined;
          }
          /**
           * Return an iterator of (node, degree) tuples.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns An iterator of (node, degree) tuples.
           */

        }, {
          key: "degreeIter",
          value: /*#__PURE__*/regeneratorRuntime.mark(function degreeIter(attr) {
            var _iteratorNormalCompletion50, _didIteratorError50, _iteratorError50, _iterator50, _step50, _ref39, _ref40, node;

            return regeneratorRuntime.wrap(function degreeIter$(_context10) {
              while (1) {
                switch (_context10.prev = _context10.next) {
                  case 0:
                    _iteratorNormalCompletion50 = true;
                    _didIteratorError50 = false;
                    _iteratorError50 = undefined;
                    _context10.prev = 3;
                    _iterator50 = this.nodes()[Symbol.iterator]();

                  case 5:
                    if (_iteratorNormalCompletion50 = (_step50 = _iterator50.next()).done) {
                      _context10.next = 14;
                      break;
                    }

                    _ref39 = _step50.value;
                    _ref40 = _slicedToArray(_ref39, 1);
                    node = _ref40[0];
                    _context10.next = 11;
                    return [node, this.degree(node, attr)];

                  case 11:
                    _iteratorNormalCompletion50 = true;
                    _context10.next = 5;
                    break;

                  case 14:
                    _context10.next = 20;
                    break;

                  case 16:
                    _context10.prev = 16;
                    _context10.t0 = _context10["catch"](3);
                    _didIteratorError50 = true;
                    _iteratorError50 = _context10.t0;

                  case 20:
                    _context10.prev = 20;
                    _context10.prev = 21;

                    if (!_iteratorNormalCompletion50 && _iterator50.return) {
                      _iterator50.return();
                    }

                  case 23:
                    _context10.prev = 23;

                    if (!_didIteratorError50) {
                      _context10.next = 26;
                      break;
                    }

                    throw _iteratorError50;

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
          /**
           * Return a Map of (node, degree) key/value pairs.
           * @param attr The edge attribute that holds the numerical value used as a weight. If not defined,
           * then each edge has weight 1.
           * @returns A map with nodes as keys and degree as values.
           */

        }, {
          key: "degreeMap",
          value: function degreeMap(attr) {
            return new Map(this.degreeIter(attr));
          }
          /**
           * Remove all nodes and edges from the graph.
           * This also removes all graph, node, and edge attributes.
           */

        }, {
          key: "clear",
          value: function clear() {
            this.edge.clear();
            this.node.clear();
            this.graph = new Map();
          }
          /**
           * Return a (deep) copy of the graph.
           * This makes a complete copy of the graph including all of the node or edge attributes.
           * @returns A (deep) copy of this graph.
           */

        }, {
          key: "copy",
          value: function copy() {
            return ts_deepcopy_1.default(this);
          }
          /**
           * Add a path.
           * A path is a series of connected nodes.
           * @param nodes A path will be constructed from the nodes (in order) and added to the graph.
           * @param attrs Attributes to add to every edge in cycle.
           */

        }, {
          key: "addPath",
          value: function addPath(nodes, attrs) {
            var nlist = Array.from(nodes);
            for (var i = 0; i < nlist.length - 1; i++) {
              this.addEdge(nlist[i], nlist[i + 1], attrs);
            }
          }
          /**
           * Add a cycle.
           * A cycle is a series of connected nodes that start and end at the same node.
           *
           * @param nodes A cycle will be constructed from the nodes (in order) and added to the graph.
           * @param attrs Attributes to add to every edge in cycle.
           */

        }, {
          key: "addCycle",
          value: function addCycle(nodes, attrs) {
            this.addPath(nodes, attrs);
            var nlist = Array.from(nodes);
            // Add edge between last and first nodes
            this.addEdge(nlist[nlist.length - 1], nlist[0], attrs);
          }
        }, {
          key: "isEmpty",

          /**
           * True if graph has zero nodes, False otherwise.
           */
          get: function get() {
            return this.node.size > 0;
          }
          /**
           * The number of nodes in the graph.
           */

        }, {
          key: "length",
          get: function get() {
            return this.nodeCount();
          }
        }], [{
          key: "fromEdges",
          value: function fromEdges(edgeList, attrs) {
            var result = new Graph(attrs);
            var _iteratorNormalCompletion51 = true;
            var _didIteratorError51 = false;
            var _iteratorError51 = undefined;

            try {
              for (var _iterator51 = edgeList[Symbol.iterator](), _step51; !(_iteratorNormalCompletion51 = (_step51 = _iterator51.next()).done); _iteratorNormalCompletion51 = true) {
                var _ref41 = _step51.value;

                var _ref42 = _slicedToArray(_ref41, 3);

                var u = _ref42[0];
                var v = _ref42[1];
                var attr = _ref42[2];

                result.addEdge(u, v, attr);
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

            return result;
          }
        }, {
          key: "fromAdjacency",
          value: function fromAdjacency(adjacencyMap, attrs) {
            var result = new Graph(attrs);
            var _iteratorNormalCompletion52 = true;
            var _didIteratorError52 = false;
            var _iteratorError52 = undefined;

            try {
              for (var _iterator52 = adjacencyMap[Symbol.iterator](), _step52; !(_iteratorNormalCompletion52 = (_step52 = _iterator52.next()).done); _iteratorNormalCompletion52 = true) {
                var _ref43 = _step52.value;

                var _ref44 = _slicedToArray(_ref43, 2);

                var u = _ref44[0];
                var nbrs = _ref44[1];
                var _iteratorNormalCompletion53 = true;
                var _didIteratorError53 = false;
                var _iteratorError53 = undefined;

                try {
                  for (var _iterator53 = nbrs[Symbol.iterator](), _step53; !(_iteratorNormalCompletion53 = (_step53 = _iterator53.next()).done); _iteratorNormalCompletion53 = true) {
                    var _ref45 = _step53.value;

                    var _ref46 = _slicedToArray(_ref45, 2);

                    var v = _ref46[0];
                    var attr = _ref46[1];

                    result.addEdge(u, v, attr);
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

            return result;
          }
        }, {
          key: "fromNeighbors",
          value: function fromNeighbors(neighborsMap, attrs) {
            var result = new Graph(attrs);
            neighborsMap.forEach(function (nbrs, node) {
              nbrs.forEach(function (nbr) {
                return result.addEdge(node, nbr);
              });
            });
            return result;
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
          };var o;!function (e) {
            e.execute = function (t) {
              var r;return null === t ? r = t : Array.isArray(t) ? (r = [], t.forEach(function (e, t, n) {
                r.push(e);
              }), r.forEach(function (t) {
                ("object" == (typeof t === "undefined" ? "undefined" : _typeof2(t)) && t !== {} || Array.isArray(t)) && (t = e.execute(t));
              })) : "object" == (typeof t === "undefined" ? "undefined" : _typeof2(t)) ? (r = n({}, t), Object.keys(r).forEach(function (t) {
                "object" == _typeof2(r[t]) && (r[t] = e.execute(r[t]));
              })) : r = t, r;
            };
          }(o || (o = {}));
        }, function (e, t, r) {
          e.exports = r(0);
        }]);
      });
    }, {}], 68: [function (require, module, exports) {
      if (typeof Object.create === 'function') {
        // implementation from standard node.js 'util' module
        module.exports = function inherits(ctor, superCtor) {
          ctor.super_ = superCtor;
          ctor.prototype = Object.create(superCtor.prototype, {
            constructor: {
              value: ctor,
              enumerable: false,
              writable: true,
              configurable: true
            }
          });
        };
      } else {
        // old school shim for old browsers
        module.exports = function inherits(ctor, superCtor) {
          ctor.super_ = superCtor;
          var TempCtor = function TempCtor() {};
          TempCtor.prototype = superCtor.prototype;
          ctor.prototype = new TempCtor();
          ctor.prototype.constructor = ctor;
        };
      }
    }, {}], 69: [function (require, module, exports) {
      module.exports = function isBuffer(arg) {
        return arg && (typeof arg === "undefined" ? "undefined" : _typeof2(arg)) === 'object' && typeof arg.copy === 'function' && typeof arg.fill === 'function' && typeof arg.readUInt8 === 'function';
      };
    }, {}], 70: [function (require, module, exports) {
      (function (process, global) {
        // Copyright Joyent, Inc. and other Node contributors.
        //
        // Permission is hereby granted, free of charge, to any person obtaining a
        // copy of this software and associated documentation files (the
        // "Software"), to deal in the Software without restriction, including
        // without limitation the rights to use, copy, modify, merge, publish,
        // distribute, sublicense, and/or sell copies of the Software, and to permit
        // persons to whom the Software is furnished to do so, subject to the
        // following conditions:
        //
        // The above copyright notice and this permission notice shall be included
        // in all copies or substantial portions of the Software.
        //
        // THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
        // OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
        // MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN
        // NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
        // DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
        // OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE
        // USE OR OTHER DEALINGS IN THE SOFTWARE.

        var formatRegExp = /%[sdj%]/g;
        exports.format = function (f) {
          if (!isString(f)) {
            var objects = [];
            for (var i = 0; i < arguments.length; i++) {
              objects.push(inspect(arguments[i]));
            }
            return objects.join(' ');
          }

          var i = 1;
          var args = arguments;
          var len = args.length;
          var str = String(f).replace(formatRegExp, function (x) {
            if (x === '%%') return '%';
            if (i >= len) return x;
            switch (x) {
              case '%s':
                return String(args[i++]);
              case '%d':
                return Number(args[i++]);
              case '%j':
                try {
                  return JSON.stringify(args[i++]);
                } catch (_) {
                  return '[Circular]';
                }
              default:
                return x;
            }
          });
          for (var x = args[i]; i < len; x = args[++i]) {
            if (isNull(x) || !isObject(x)) {
              str += ' ' + x;
            } else {
              str += ' ' + inspect(x);
            }
          }
          return str;
        };

        // Mark that a method should not be used.
        // Returns a modified function which warns once by default.
        // If --no-deprecation is set, then it is a no-op.
        exports.deprecate = function (fn, msg) {
          // Allow for deprecating things in the process of starting up.
          if (isUndefined(global.process)) {
            return function () {
              return exports.deprecate(fn, msg).apply(this, arguments);
            };
          }

          if (process.noDeprecation === true) {
            return fn;
          }

          var warned = false;
          function deprecated() {
            if (!warned) {
              if (process.throwDeprecation) {
                throw new Error(msg);
              } else if (process.traceDeprecation) {
                console.trace(msg);
              } else {
                console.error(msg);
              }
              warned = true;
            }
            return fn.apply(this, arguments);
          }

          return deprecated;
        };

        var debugs = {};
        var debugEnviron;
        exports.debuglog = function (set) {
          if (isUndefined(debugEnviron)) debugEnviron = process.env.NODE_DEBUG || '';
          set = set.toUpperCase();
          if (!debugs[set]) {
            if (new RegExp('\\b' + set + '\\b', 'i').test(debugEnviron)) {
              var pid = process.pid;
              debugs[set] = function () {
                var msg = exports.format.apply(exports, arguments);
                console.error('%s %d: %s', set, pid, msg);
              };
            } else {
              debugs[set] = function () {};
            }
          }
          return debugs[set];
        };

        /**
         * Echos the value of a value. Trys to print the value out
         * in the best way possible given the different types.
         *
         * @param {Object} obj The object to print out.
         * @param {Object} opts Optional options object that alters the output.
         */
        /* legacy: obj, showHidden, depth, colors*/
        function inspect(obj, opts) {
          // default options
          var ctx = {
            seen: [],
            stylize: stylizeNoColor
          };
          // legacy...
          if (arguments.length >= 3) ctx.depth = arguments[2];
          if (arguments.length >= 4) ctx.colors = arguments[3];
          if (isBoolean(opts)) {
            // legacy...
            ctx.showHidden = opts;
          } else if (opts) {
            // got an "options" object
            exports._extend(ctx, opts);
          }
          // set default options
          if (isUndefined(ctx.showHidden)) ctx.showHidden = false;
          if (isUndefined(ctx.depth)) ctx.depth = 2;
          if (isUndefined(ctx.colors)) ctx.colors = false;
          if (isUndefined(ctx.customInspect)) ctx.customInspect = true;
          if (ctx.colors) ctx.stylize = stylizeWithColor;
          return formatValue(ctx, obj, ctx.depth);
        }
        exports.inspect = inspect;

        // http://en.wikipedia.org/wiki/ANSI_escape_code#graphics
        inspect.colors = {
          'bold': [1, 22],
          'italic': [3, 23],
          'underline': [4, 24],
          'inverse': [7, 27],
          'white': [37, 39],
          'grey': [90, 39],
          'black': [30, 39],
          'blue': [34, 39],
          'cyan': [36, 39],
          'green': [32, 39],
          'magenta': [35, 39],
          'red': [31, 39],
          'yellow': [33, 39]
        };

        // Don't use 'blue' not visible on cmd.exe
        inspect.styles = {
          'special': 'cyan',
          'number': 'yellow',
          'boolean': 'yellow',
          'undefined': 'grey',
          'null': 'bold',
          'string': 'green',
          'date': 'magenta',
          // "name": intentionally not styling
          'regexp': 'red'
        };

        function stylizeWithColor(str, styleType) {
          var style = inspect.styles[styleType];

          if (style) {
            return "\x1B[" + inspect.colors[style][0] + 'm' + str + "\x1B[" + inspect.colors[style][1] + 'm';
          } else {
            return str;
          }
        }

        function stylizeNoColor(str, styleType) {
          return str;
        }

        function arrayToHash(array) {
          var hash = {};

          array.forEach(function (val, idx) {
            hash[val] = true;
          });

          return hash;
        }

        function formatValue(ctx, value, recurseTimes) {
          // Provide a hook for user-specified inspect functions.
          // Check that value is an object with an inspect function on it
          if (ctx.customInspect && value && isFunction(value.inspect) &&
          // Filter out the util module, it's inspect function is special
          value.inspect !== exports.inspect &&
          // Also filter out any prototype objects using the circular check.
          !(value.constructor && value.constructor.prototype === value)) {
            var ret = value.inspect(recurseTimes, ctx);
            if (!isString(ret)) {
              ret = formatValue(ctx, ret, recurseTimes);
            }
            return ret;
          }

          // Primitive types cannot have properties
          var primitive = formatPrimitive(ctx, value);
          if (primitive) {
            return primitive;
          }

          // Look up the keys of the object.
          var keys = Object.keys(value);
          var visibleKeys = arrayToHash(keys);

          if (ctx.showHidden) {
            keys = Object.getOwnPropertyNames(value);
          }

          // IE doesn't make error fields non-enumerable
          // http://msdn.microsoft.com/en-us/library/ie/dww52sbt(v=vs.94).aspx
          if (isError(value) && (keys.indexOf('message') >= 0 || keys.indexOf('description') >= 0)) {
            return formatError(value);
          }

          // Some type of object without properties can be shortcutted.
          if (keys.length === 0) {
            if (isFunction(value)) {
              var name = value.name ? ': ' + value.name : '';
              return ctx.stylize('[Function' + name + ']', 'special');
            }
            if (isRegExp(value)) {
              return ctx.stylize(RegExp.prototype.toString.call(value), 'regexp');
            }
            if (isDate(value)) {
              return ctx.stylize(Date.prototype.toString.call(value), 'date');
            }
            if (isError(value)) {
              return formatError(value);
            }
          }

          var base = '',
              array = false,
              braces = ['{', '}'];

          // Make Array say that they are Array
          if (isArray(value)) {
            array = true;
            braces = ['[', ']'];
          }

          // Make functions say that they are functions
          if (isFunction(value)) {
            var n = value.name ? ': ' + value.name : '';
            base = ' [Function' + n + ']';
          }

          // Make RegExps say that they are RegExps
          if (isRegExp(value)) {
            base = ' ' + RegExp.prototype.toString.call(value);
          }

          // Make dates with properties first say the date
          if (isDate(value)) {
            base = ' ' + Date.prototype.toUTCString.call(value);
          }

          // Make error with message first say the error
          if (isError(value)) {
            base = ' ' + formatError(value);
          }

          if (keys.length === 0 && (!array || value.length == 0)) {
            return braces[0] + base + braces[1];
          }

          if (recurseTimes < 0) {
            if (isRegExp(value)) {
              return ctx.stylize(RegExp.prototype.toString.call(value), 'regexp');
            } else {
              return ctx.stylize('[Object]', 'special');
            }
          }

          ctx.seen.push(value);

          var output;
          if (array) {
            output = formatArray(ctx, value, recurseTimes, visibleKeys, keys);
          } else {
            output = keys.map(function (key) {
              return formatProperty(ctx, value, recurseTimes, visibleKeys, key, array);
            });
          }

          ctx.seen.pop();

          return reduceToSingleString(output, base, braces);
        }

        function formatPrimitive(ctx, value) {
          if (isUndefined(value)) return ctx.stylize('undefined', 'undefined');
          if (isString(value)) {
            var simple = '\'' + JSON.stringify(value).replace(/^"|"$/g, '').replace(/'/g, "\\'").replace(/\\"/g, '"') + '\'';
            return ctx.stylize(simple, 'string');
          }
          if (isNumber(value)) return ctx.stylize('' + value, 'number');
          if (isBoolean(value)) return ctx.stylize('' + value, 'boolean');
          // For some reason typeof null is "object", so special case here.
          if (isNull(value)) return ctx.stylize('null', 'null');
        }

        function formatError(value) {
          return '[' + Error.prototype.toString.call(value) + ']';
        }

        function formatArray(ctx, value, recurseTimes, visibleKeys, keys) {
          var output = [];
          for (var i = 0, l = value.length; i < l; ++i) {
            if (hasOwnProperty(value, String(i))) {
              output.push(formatProperty(ctx, value, recurseTimes, visibleKeys, String(i), true));
            } else {
              output.push('');
            }
          }
          keys.forEach(function (key) {
            if (!key.match(/^\d+$/)) {
              output.push(formatProperty(ctx, value, recurseTimes, visibleKeys, key, true));
            }
          });
          return output;
        }

        function formatProperty(ctx, value, recurseTimes, visibleKeys, key, array) {
          var name, str, desc;
          desc = Object.getOwnPropertyDescriptor(value, key) || { value: value[key] };
          if (desc.get) {
            if (desc.set) {
              str = ctx.stylize('[Getter/Setter]', 'special');
            } else {
              str = ctx.stylize('[Getter]', 'special');
            }
          } else {
            if (desc.set) {
              str = ctx.stylize('[Setter]', 'special');
            }
          }
          if (!hasOwnProperty(visibleKeys, key)) {
            name = '[' + key + ']';
          }
          if (!str) {
            if (ctx.seen.indexOf(desc.value) < 0) {
              if (isNull(recurseTimes)) {
                str = formatValue(ctx, desc.value, null);
              } else {
                str = formatValue(ctx, desc.value, recurseTimes - 1);
              }
              if (str.indexOf('\n') > -1) {
                if (array) {
                  str = str.split('\n').map(function (line) {
                    return '  ' + line;
                  }).join('\n').substr(2);
                } else {
                  str = '\n' + str.split('\n').map(function (line) {
                    return '   ' + line;
                  }).join('\n');
                }
              }
            } else {
              str = ctx.stylize('[Circular]', 'special');
            }
          }
          if (isUndefined(name)) {
            if (array && key.match(/^\d+$/)) {
              return str;
            }
            name = JSON.stringify('' + key);
            if (name.match(/^"([a-zA-Z_][a-zA-Z_0-9]*)"$/)) {
              name = name.substr(1, name.length - 2);
              name = ctx.stylize(name, 'name');
            } else {
              name = name.replace(/'/g, "\\'").replace(/\\"/g, '"').replace(/(^"|"$)/g, "'");
              name = ctx.stylize(name, 'string');
            }
          }

          return name + ': ' + str;
        }

        function reduceToSingleString(output, base, braces) {
          var numLinesEst = 0;
          var length = output.reduce(function (prev, cur) {
            numLinesEst++;
            if (cur.indexOf('\n') >= 0) numLinesEst++;
            return prev + cur.replace(/\u001b\[\d\d?m/g, '').length + 1;
          }, 0);

          if (length > 60) {
            return braces[0] + (base === '' ? '' : base + '\n ') + ' ' + output.join(',\n  ') + ' ' + braces[1];
          }

          return braces[0] + base + ' ' + output.join(', ') + ' ' + braces[1];
        }

        // NOTE: These type checking functions intentionally don't use `instanceof`
        // because it is fragile and can be easily faked with `Object.create()`.
        function isArray(ar) {
          return Array.isArray(ar);
        }
        exports.isArray = isArray;

        function isBoolean(arg) {
          return typeof arg === 'boolean';
        }
        exports.isBoolean = isBoolean;

        function isNull(arg) {
          return arg === null;
        }
        exports.isNull = isNull;

        function isNullOrUndefined(arg) {
          return arg == null;
        }
        exports.isNullOrUndefined = isNullOrUndefined;

        function isNumber(arg) {
          return typeof arg === 'number';
        }
        exports.isNumber = isNumber;

        function isString(arg) {
          return typeof arg === 'string';
        }
        exports.isString = isString;

        function isSymbol(arg) {
          return (typeof arg === "undefined" ? "undefined" : _typeof2(arg)) === 'symbol';
        }
        exports.isSymbol = isSymbol;

        function isUndefined(arg) {
          return arg === void 0;
        }
        exports.isUndefined = isUndefined;

        function isRegExp(re) {
          return isObject(re) && objectToString(re) === '[object RegExp]';
        }
        exports.isRegExp = isRegExp;

        function isObject(arg) {
          return (typeof arg === "undefined" ? "undefined" : _typeof2(arg)) === 'object' && arg !== null;
        }
        exports.isObject = isObject;

        function isDate(d) {
          return isObject(d) && objectToString(d) === '[object Date]';
        }
        exports.isDate = isDate;

        function isError(e) {
          return isObject(e) && (objectToString(e) === '[object Error]' || e instanceof Error);
        }
        exports.isError = isError;

        function isFunction(arg) {
          return typeof arg === 'function';
        }
        exports.isFunction = isFunction;

        function isPrimitive(arg) {
          return arg === null || typeof arg === 'boolean' || typeof arg === 'number' || typeof arg === 'string' || (typeof arg === "undefined" ? "undefined" : _typeof2(arg)) === 'symbol' || // ES6 symbol
          typeof arg === 'undefined';
        }
        exports.isPrimitive = isPrimitive;

        exports.isBuffer = require('./support/isBuffer');

        function objectToString(o) {
          return Object.prototype.toString.call(o);
        }

        function pad(n) {
          return n < 10 ? '0' + n.toString(10) : n.toString(10);
        }

        var months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

        // 26 Feb 16:19:34
        function timestamp() {
          var d = new Date();
          var time = [pad(d.getHours()), pad(d.getMinutes()), pad(d.getSeconds())].join(':');
          return [d.getDate(), months[d.getMonth()], time].join(' ');
        }

        // log is just a thin wrapper to console.log that prepends a timestamp
        exports.log = function () {
          console.log('%s - %s', timestamp(), exports.format.apply(exports, arguments));
        };

        /**
         * Inherit the prototype methods from one constructor into another.
         *
         * The Function.prototype.inherits from lang.js rewritten as a standalone
         * function (not on Function.prototype). NOTE: If this file is to be loaded
         * during bootstrapping this function needs to be rewritten using some native
         * functions as prototype setup using normal JavaScript does not work as
         * expected during bootstrapping (see mirror.js in r114903).
         *
         * @param {function} ctor Constructor function which needs to inherit the
         *     prototype.
         * @param {function} superCtor Constructor function to inherit prototype from.
         */
        exports.inherits = require('inherits');

        exports._extend = function (origin, add) {
          // Don't do anything if add isn't an object
          if (!add || !isObject(add)) return origin;

          var keys = Object.keys(add);
          var i = keys.length;
          while (i--) {
            origin[keys[i]] = add[keys[i]];
          }
          return origin;
        };

        function hasOwnProperty(obj, prop) {
          return Object.prototype.hasOwnProperty.call(obj, prop);
        }
      }).call(this, require('_process'), typeof global !== "undefined" ? global : typeof self !== "undefined" ? self : typeof window !== "undefined" ? window : {});
    }, { "./support/isBuffer": 69, "_process": 23, "inherits": 68 }], 71: [function (require, module, exports) {
      var v1 = require('./v1');
      var v4 = require('./v4');

      var uuid = v4;
      uuid.v1 = v1;
      uuid.v4 = v4;

      module.exports = uuid;
    }, { "./v1": 74, "./v4": 75 }], 72: [function (require, module, exports) {
      /**
       * Convert array of 16 byte values to UUID string format of the form:
       * XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX
       */
      var byteToHex = [];
      for (var i = 0; i < 256; ++i) {
        byteToHex[i] = (i + 0x100).toString(16).substr(1);
      }

      function bytesToUuid(buf, offset) {
        var i = offset || 0;
        var bth = byteToHex;
        return bth[buf[i++]] + bth[buf[i++]] + bth[buf[i++]] + bth[buf[i++]] + '-' + bth[buf[i++]] + bth[buf[i++]] + '-' + bth[buf[i++]] + bth[buf[i++]] + '-' + bth[buf[i++]] + bth[buf[i++]] + '-' + bth[buf[i++]] + bth[buf[i++]] + bth[buf[i++]] + bth[buf[i++]] + bth[buf[i++]] + bth[buf[i++]];
      }

      module.exports = bytesToUuid;
    }, {}], 73: [function (require, module, exports) {
      (function (global) {
        // Unique ID creation requires a high quality random # generator.  In the
        // browser this is a little complicated due to unknown quality of Math.random()
        // and inconsistent support for the `crypto` API.  We do the best we can via
        // feature-detection
        var rng;

        var crypto = global.crypto || global.msCrypto; // for IE 11
        if (crypto && crypto.getRandomValues) {
          // WHATWG crypto RNG - http://wiki.whatwg.org/wiki/Crypto
          var rnds8 = new Uint8Array(16); // eslint-disable-line no-undef
          rng = function whatwgRNG() {
            crypto.getRandomValues(rnds8);
            return rnds8;
          };
        }

        if (!rng) {
          // Math.random()-based (RNG)
          //
          // If all else fails, use Math.random().  It's fast, but is of unspecified
          // quality.
          var rnds = new Array(16);
          rng = function rng() {
            for (var i = 0, r; i < 16; i++) {
              if ((i & 0x03) === 0) r = Math.random() * 0x100000000;
              rnds[i] = r >>> ((i & 0x03) << 3) & 0xff;
            }

            return rnds;
          };
        }

        module.exports = rng;
      }).call(this, typeof global !== "undefined" ? global : typeof self !== "undefined" ? self : typeof window !== "undefined" ? window : {});
    }, {}], 74: [function (require, module, exports) {
      var rng = require('./lib/rng');
      var bytesToUuid = require('./lib/bytesToUuid');

      // **`v1()` - Generate time-based UUID**
      //
      // Inspired by https://github.com/LiosK/UUID.js
      // and http://docs.python.org/library/uuid.html

      // random #'s we need to init node and clockseq
      var _seedBytes = rng();

      // Per 4.5, create and 48-bit node id, (47 random bits + multicast bit = 1)
      var _nodeId = [_seedBytes[0] | 0x01, _seedBytes[1], _seedBytes[2], _seedBytes[3], _seedBytes[4], _seedBytes[5]];

      // Per 4.2.2, randomize (14 bit) clockseq
      var _clockseq = (_seedBytes[6] << 8 | _seedBytes[7]) & 0x3fff;

      // Previous uuid creation time
      var _lastMSecs = 0,
          _lastNSecs = 0;

      // See https://github.com/broofa/node-uuid for API details
      function v1(options, buf, offset) {
        var i = buf && offset || 0;
        var b = buf || [];

        options = options || {};

        var clockseq = options.clockseq !== undefined ? options.clockseq : _clockseq;

        // UUID timestamps are 100 nano-second units since the Gregorian epoch,
        // (1582-10-15 00:00).  JSNumbers aren't precise enough for this, so
        // time is handled internally as 'msecs' (integer milliseconds) and 'nsecs'
        // (100-nanoseconds offset from msecs) since unix epoch, 1970-01-01 00:00.
        var msecs = options.msecs !== undefined ? options.msecs : new Date().getTime();

        // Per 4.2.1.2, use count of uuid's generated during the current clock
        // cycle to simulate higher resolution clock
        var nsecs = options.nsecs !== undefined ? options.nsecs : _lastNSecs + 1;

        // Time since last uuid creation (in msecs)
        var dt = msecs - _lastMSecs + (nsecs - _lastNSecs) / 10000;

        // Per 4.2.1.2, Bump clockseq on clock regression
        if (dt < 0 && options.clockseq === undefined) {
          clockseq = clockseq + 1 & 0x3fff;
        }

        // Reset nsecs if clock regresses (new clockseq) or we've moved onto a new
        // time interval
        if ((dt < 0 || msecs > _lastMSecs) && options.nsecs === undefined) {
          nsecs = 0;
        }

        // Per 4.2.1.2 Throw error if too many uuids are requested
        if (nsecs >= 10000) {
          throw new Error('uuid.v1(): Can\'t create more than 10M uuids/sec');
        }

        _lastMSecs = msecs;
        _lastNSecs = nsecs;
        _clockseq = clockseq;

        // Per 4.1.4 - Convert from unix epoch to Gregorian epoch
        msecs += 12219292800000;

        // `time_low`
        var tl = ((msecs & 0xfffffff) * 10000 + nsecs) % 0x100000000;
        b[i++] = tl >>> 24 & 0xff;
        b[i++] = tl >>> 16 & 0xff;
        b[i++] = tl >>> 8 & 0xff;
        b[i++] = tl & 0xff;

        // `time_mid`
        var tmh = msecs / 0x100000000 * 10000 & 0xfffffff;
        b[i++] = tmh >>> 8 & 0xff;
        b[i++] = tmh & 0xff;

        // `time_high_and_version`
        b[i++] = tmh >>> 24 & 0xf | 0x10; // include version
        b[i++] = tmh >>> 16 & 0xff;

        // `clock_seq_hi_and_reserved` (Per 4.2.2 - include variant)
        b[i++] = clockseq >>> 8 | 0x80;

        // `clock_seq_low`
        b[i++] = clockseq & 0xff;

        // `node`
        var node = options.node || _nodeId;
        for (var n = 0; n < 6; ++n) {
          b[i + n] = node[n];
        }

        return buf ? buf : bytesToUuid(b);
      }

      module.exports = v1;
    }, { "./lib/bytesToUuid": 72, "./lib/rng": 73 }], 75: [function (require, module, exports) {
      var rng = require('./lib/rng');
      var bytesToUuid = require('./lib/bytesToUuid');

      function v4(options, buf, offset) {
        var i = buf && offset || 0;

        if (typeof options == 'string') {
          buf = options == 'binary' ? new Array(16) : null;
          options = null;
        }
        options = options || {};

        var rnds = options.random || (options.rng || rng)();

        // Per 4.4, set bits for version and `clock_seq_hi_and_reserved`
        rnds[6] = rnds[6] & 0x0f | 0x40;
        rnds[8] = rnds[8] & 0x3f | 0x80;

        // Copy bytes to buffer, if provided
        if (buf) {
          for (var ii = 0; ii < 16; ++ii) {
            buf[i + ii] = rnds[ii];
          }
        }

        return buf || bytesToUuid(rnds);
      }

      module.exports = v4;
    }, { "./lib/bytesToUuid": 72, "./lib/rng": 73 }], 76: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var HistogramManager_1 = require("./Sketches/Managers/HistogramManager");

      var EventManager = function () {
        function EventManager() {
          _classCallCheck(this, EventManager);
        }

        _createClass(EventManager, null, [{
          key: "publish",
          value: function publish(event) {
            var internal = EventManager.internalEvents.get(event.name);
            var topic = internal ? internal.topic : "events.start";
            var data = {
              association: internal ? internal.name : event.name,
              timestamp: event.timestamp
            };
            pubsub.publishSync(topic, data);
          }
        }]);

        return EventManager;
      }();

      EventManager.internalEvents = new Map([["sdk-launch", {
        name: "sdk_launch", topic: HistogramManager_1.Topic.eventsStart
      }], ["app-active", {
        name: "app_active", topic: HistogramManager_1.Topic.eventsStart
      }], ["app-inactive", {
        name: "app_active", topic: HistogramManager_1.Topic.eventsEnd
      }]]);
      exports.EventManager = EventManager;
    }, { "./Sketches/Managers/HistogramManager": 88, "pubsub-js": 24 }], 77: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var luxon_1 = require("luxon");

      var Feature = function () {
        function Feature(type, value, association) {
          _classCallCheck(this, Feature);

          this.created = luxon_1.DateTime.local().toISO();
          this.type = type;
          this.value = value;
          this.association = association;
        }

        _createClass(Feature, [{
          key: "getVector",
          value: function getVector() {
            switch (this.type) {
              case Feature.Type.double:
              case Feature.Type.int:
              case Feature.Type.boolean:
                var value = this.value;
                if (value !== undefined) {
                  if (value instanceof Array) {
                    return value.map(function (n) {
                      return n;
                    });
                  }
                  return [value];
                }
                break;
              case Feature.Type.string:
                return;
            }
            return;
          }
        }]);

        return Feature;
      }();

      exports.Feature = Feature;
      (function (Feature) {
        var Type = void 0;
        (function (Type) {
          Type["int"] = "int";
          Type["double"] = "double";
          Type["string"] = "string";
          Type["boolean"] = "boolean";
        })(Type = Feature.Type || (Feature.Type = {}));

        var Publisher = function () {
          function Publisher() {
            _classCallCheck(this, Publisher);
          }

          _createClass(Publisher, [{
            key: "publish",
            value: function publish(key, generated) {
              var _iteratorNormalCompletion54 = true;
              var _didIteratorError54 = false;
              var _iteratorError54 = undefined;

              try {
                for (var _iterator54 = generated[Symbol.iterator](), _step54; !(_iteratorNormalCompletion54 = (_step54 = _iterator54.next()).done); _iteratorNormalCompletion54 = true) {
                  var _ref47 = _step54.value;

                  var _ref48 = _slicedToArray(_ref47, 2);

                  var theme = _ref48[0];
                  var generator = _ref48[1];

                  var features = generator();
                  if (features) {
                    var _iteratorNormalCompletion55 = true;
                    var _didIteratorError55 = false;
                    var _iteratorError55 = undefined;

                    try {
                      for (var _iterator55 = features[Symbol.iterator](), _step55; !(_iteratorNormalCompletion55 = (_step55 = _iterator55.next()).done); _iteratorNormalCompletion55 = true) {
                        var _ref49 = _step55.value;

                        var _ref50 = _slicedToArray(_ref49, 2);

                        var name = _ref50[0];
                        var feature = _ref50[1];

                        var topic = ["features", key, theme, name].join(".");
                        pubsub.publishSync(topic, feature);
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
            }
          }]);

          return Publisher;
        }();

        Feature.Publisher = Publisher;
      })(Feature = exports.Feature || (exports.Feature = {}));
    }, { "luxon": 22, "pubsub-js": 24 }], 78: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var rug = require("textile-rug");
      var textile_needlepoint_1 = require("textile-needlepoint");

      var GPSManager = function (_textile_needlepoint_) {
        _inherits(GPSManager, _textile_needlepoint_);

        _createClass(GPSManager, null, [{
          key: "fromJSON",
          value: function fromJSON(json) {
            try {
              return _get(GPSManager.__proto__ || Object.getPrototypeOf(GPSManager), "_fromJSON", this).call(this, GPSManager, json);
            } catch (error) {
              rug.log(error.toString(), "Error parsing GPS.Manager");
              return new GPSManager();
            }
          }
        }]);

        function GPSManager(state) {
          _classCallCheck(this, GPSManager);

          var _this24 = _possibleConstructorReturn(this, (GPSManager.__proto__ || Object.getPrototypeOf(GPSManager)).call(this, state));

          pubsub.subscribe("places.merge", function (topic, data) {
            _this24.handleMerge(data.updated, data.removed);
          });
          pubsub.subscribe("places.remove", function (topic, data) {
            _this24.handleRemove(data);
          });
          return _this24;
        }

        _createClass(GPSManager, [{
          key: "publish",
          value: function publish(name, data) {
            pubsub.publishSync(name, data);
          }
        }]);

        return GPSManager;
      }(textile_needlepoint_1.GPS.Manager);

      exports.GPSManager = GPSManager;
    }, { "pubsub-js": 24, "textile-needlepoint": 33, "textile-rug": 57 }], 79: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var save_1 = require("./save");
      var stream_1 = require("./stream");
      var textile_needlepoint_1 = require("textile-needlepoint");
      var GPSManager_1 = require("./Locations/GPSManager");
      var textile_places_1 = require("textile-places");
      var TagsManager_1 = require("./Sketches/Managers/TagsManager");
      var CyclesManager_1 = require("./Sketches/Managers/CyclesManager");
      var TransitionsManager_1 = require("./Sketches/Managers/TransitionsManager");
      var Tick_1 = require("./Tick");
      var CircularHistograms_1 = require("./Sketches/Managers/CircularHistograms");
      var LinearHistograms_1 = require("./Sketches/Managers/LinearHistograms");
      var StateManager_1 = require("./StateManager");
      var EventManager_1 = require("./EventManager");
      var ModelManager_1 = require("./Models/Managers/ModelManager");

      var Loom = function () {
        function Loom(json) {
          var _this25 = this;

          _classCallCheck(this, Loom);

          this.features = new Map();
          this.gpsManager = json.gpsManager ? GPSManager_1.GPSManager.fromJSON(json.gpsManager) : new GPSManager_1.GPSManager();
          this.wifiManager = json.wifiManager ? textile_needlepoint_1.WiFi.Manager.fromJSON(json.wifiManager) : new textile_needlepoint_1.WiFi.Manager();
          this.wifiVisits = json.wifiVisits ? textile_needlepoint_1.WiFi.Visits.fromJSON(json.wifiVisits) : new textile_needlepoint_1.WiFi.Visits();
          this.stateManager = json.stateManager ? StateManager_1.StateManager.fromJSON(json.stateManager) : new StateManager_1.StateManager();
          this.places = json.places ? textile_places_1.Places.Manager.fromJSON(json.places) : new textile_places_1.Places.Manager([]);
          this.transitions = json.transitions ? TransitionsManager_1.TransitionsManager.fromJSON(json.transitions) : new TransitionsManager_1.TransitionsManager([]);
          this.tags = json.tags ? TagsManager_1.TagsManager.fromJSON(json.tags) : new TagsManager_1.TagsManager([]);
          this.cycles = json.cycles ? CyclesManager_1.CyclesManager.fromJSON(json.cycles) : new CyclesManager_1.CyclesManager([]);
          this.circularHistograms = json.circularHistograms ? CircularHistograms_1.CircularHistograms.fromJSON(json.circularHistograms) : new CircularHistograms_1.CircularHistograms(new Map());
          this.linearHistograms = json.linearHistograms ? LinearHistograms_1.LinearHistograms.fromJSON(json.linearHistograms) : new LinearHistograms_1.LinearHistograms(new Map());
          this.models = new ModelManager_1.ModelManager();
          pubsub.subscribe("features", function (topic, data) {
            var name = topic.split(".").slice(1).join(".");
            _this25.features.set(name, data);
          });
        }

        _createClass(Loom, [{
          key: "updateWith",
          value: function updateWith(json) {
            var tick = Tick_1.getTickFrom(json);
            if (tick) {
              this.update(tick);
            }
          }
        }, {
          key: "update",
          value: function update(tick) {
            // rug.log("Received tick...")
            switch (tick.type) {
              case Tick_1.TickType.silentPush:
                // Nothing to do
                break;
              case Tick_1.TickType.gpsVisit:
                if (tick.gpsVisit) {
                  // Update places
                  var placeId = this.places.add(tick.gpsVisit);
                  // Update gps location state
                  if (placeId) {
                    this.gpsManager.add(tick.gpsVisit, placeId);
                    // rug.log(this.gpsManager.state, "GPS State")
                  }
                }
                break;
              case Tick_1.TickType.gpsRoute:
                if (tick.gpsRoute) {
                  this.gpsManager.updateTrip(tick.gpsRoute, tick.activityRecords);
                  // rug.log(this.gpsManager.state, "GPS State")
                }
                break;
              case Tick_1.TickType.customEvent:
                if (tick.customEvent) {
                  EventManager_1.EventManager.publish(tick.customEvent);
                }
                break;
            }
            // Manually "trigger" a wifi visit event
            var wifiVisit = this.wifiVisits.update(tick.wifiRecord);
            if (wifiVisit) {
              // Update wifi location state
              this.wifiManager.add(wifiVisit, wifiVisit.bssid);
              // rug.log(this.wifiManager.state, "WiFi State")
            }
            // Update "charging" state
            switch (tick.batteryState.state) {
              case Tick_1.UIBatteryState.full:
              case Tick_1.UIBatteryState.charging:
                this.stateManager.update("charging", true, tick.batteryState.timestamp);
                break;
              case Tick_1.UIBatteryState.unplugged:
              case Tick_1.UIBatteryState.unknown:
                this.stateManager.update("charging", false, tick.batteryState.timestamp);
                break;
            }
            // Generate state manager features
            this.stateManager.generate("states");
            // Publish current location state
            this.gpsManager.publishCurrent(tick.timestamp);
            this.wifiManager.publishCurrent(tick.timestamp);
            // Run models
            this.models.update(this.features, this.gpsManager.association());
            // Stream features
            stream_1.default(this.features);
            // Clear features
            this.features.clear();
            // Save state
            save_1.default(this);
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

      Object.defineProperty(exports, "__esModule", { value: true });
      var Model_1 = require("./Model");
      var Feature_1 = require("../Feature");
      var config = require("./HomeWorkModel.json");

      var HomeWorkModel = function (_Model_1$Model) {
        _inherits(HomeWorkModel, _Model_1$Model);

        function HomeWorkModel() {
          _classCallCheck(this, HomeWorkModel);

          return _possibleConstructorReturn(this, (HomeWorkModel.__proto__ || Object.getPrototypeOf(HomeWorkModel)).call(this, config));
        }

        _createClass(HomeWorkModel, [{
          key: "generators",
          value: function generators(key, association, input) {
            return new Map([["is", function () {
              if (association) {
                return new Map([["home", new Feature_1.Feature(Feature_1.Feature.Type.string, input[0], association)], ["work", new Feature_1.Feature(Feature_1.Feature.Type.string, input[1], association)]]);
              }
              return;
            }]]);
          }
        }]);

        return HomeWorkModel;
      }(Model_1.Model);

      exports.HomeWorkModel = HomeWorkModel;
    }, { "../Feature": 77, "./HomeWorkModel.json": 80, "./Model": 83 }], 82: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var HomeWorkModel_1 = require("../HomeWorkModel");

      var ModelManager = function () {
        function ModelManager() {
          _classCallCheck(this, ModelManager);

          this.models = [];
          this.models.push(new HomeWorkModel_1.HomeWorkModel());
        }

        _createClass(ModelManager, [{
          key: "update",
          value: function update(features, association) {
            var _iteratorNormalCompletion56 = true;
            var _didIteratorError56 = false;
            var _iteratorError56 = undefined;

            try {
              for (var _iterator56 = this.models[Symbol.iterator](), _step56; !(_iteratorNormalCompletion56 = (_step56 = _iterator56.next()).done); _iteratorNormalCompletion56 = true) {
                var model = _step56.value;

                var inputs = [];
                var _iteratorNormalCompletion57 = true;
                var _didIteratorError57 = false;
                var _iteratorError57 = undefined;

                try {
                  for (var _iterator57 = model.config.features[Symbol.iterator](), _step57; !(_iteratorNormalCompletion57 = (_step57 = _iterator57.next()).done); _iteratorNormalCompletion57 = true) {
                    var name = _step57.value;

                    var feature = features.get(name);
                    if (feature) {
                      var vector = feature.getVector();
                      if (vector) {
                        inputs.push(vector);
                      }
                    }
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

                if (inputs.length === model.config.features.length) {
                  var input = [].concat.apply([], inputs);
                  model.execute(input, association);
                }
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
          }
        }]);

        return ModelManager;
      }();

      exports.ModelManager = ModelManager;
    }, { "../HomeWorkModel": 81 }], 83: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var Feature_1 = require("../Feature");
      var mixins_1 = require("../mixins");
      var nn = require("adnn/nn");
      var Tensor = require("adnn/tensor");

      var Model = function () {
        function Model(config) {
          _classCallCheck(this, Model);

          this.config = config;
          this.network = nn.deserializeJSON(config);
        }

        _createClass(Model, [{
          key: "generate",
          value: function generate(key, association, input) {
            this.publish(key, this.generators(key, association, input));
          }
        }, {
          key: "generators",
          value: function generators(key, association, input) {
            return new Map();
          }
        }, {
          key: "execute",
          value: function execute(input, association) {
            if (!this.config.networks[0] || !this.config.networks[0].inSize) {
              return;
            }
            var length = this.config.networks[0].inSize;
            if (input.length !== length) {
              return;
            }
            var data = new Tensor([length]).fromFlatArray(input);
            var result = this.network.eval(data);
            this.generate("models", association, result.data);
          }
        }]);

        return Model;
      }();

      exports.Model = Model;
      mixins_1.applyMixins(Model, [Feature_1.Feature.Publisher]);
    }, { "../Feature": 77, "../mixins": 94, "adnn/nn": 8, "adnn/tensor": 18 }], 84: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var textile_crochet_1 = require("textile-crochet");
      var HistogramManager_1 = require("./Managers/HistogramManager");
      var Feature_1 = require("../Feature");
      var mixins_1 = require("../mixins");
      var luxon_1 = require("luxon");

      var CircularHistogram = function (_textile_crochet_1$Ci) {
        _inherits(CircularHistogram, _textile_crochet_1$Ci);

        function CircularHistogram(maxBins, modulo) {
          var bins = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : [];

          _classCallCheck(this, CircularHistogram);

          return _possibleConstructorReturn(this, (CircularHistogram.__proto__ || Object.getPrototypeOf(CircularHistogram)).call(this, maxBins, modulo, bins));
        }

        _createClass(CircularHistogram, [{
          key: "generate",
          value: function generate(key, association, input) {
            this.publish(key, this.generators(key, association, input));
          }
        }, {
          key: "generators",
          value: function generators(key, association, input) {
            var _this28 = this;

            return new Map([
            /**
             * Raw counts.
             * - Description: Nothing fancy here, just a simple pass-through feature that returns raw counts.
             * - Derived: Proportion of counts that have occurred in the current bin
             */
            ["count", function () {
              var value = _this28.itemCount;
              var nearest = _this28.nearestBin(input);
              var proportion = nearest ? nearest.count / value : 0.0;
              return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["proportional", new Feature_1.Feature(Feature_1.Feature.Type.double, proportion)], ["new", new Feature_1.Feature(Feature_1.Feature.Type.boolean, value < 2)], ["familiar", new Feature_1.Feature(Feature_1.Feature.Type.boolean, value >= 2 && value <= 10)], ["known", new Feature_1.Feature(Feature_1.Feature.Type.boolean, value > 10)]]);
            }],
            /**
             * Histogram mean.
             * - Description: Mean value of the histogram.
             * - Derived: Distance between current bin and mean bin (in units of histogram)
             */
            ["mean", function () {
              var value = _this28.mean();
              if (value === undefined) {
                return;
              }
              // NOTE: We use negative distance here
              var distance = -_this28.shortestDistance(input, value);
              var scaled = distance / _this28.modulo;
              return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, distance)], ["scaled_distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, scaled)], ["earlier_than", new Feature_1.Feature(Feature_1.Feature.Type.boolean, scaled > 0)], ["later_than", new Feature_1.Feature(Feature_1.Feature.Type.boolean, scaled < 0)]]);
            }],
            /**
             * Histogram mode.
             * - Description: Center of largest bin in histogram.
             * - Derived:
             *   Distance (+ or -) in histogram units between input and the largest bin center. scaledDistanceTo is
             *   distance divided by total spread of histogram.
             */
            ["mode", function () {
              var largest = _this28.largestBin();
              if (largest === undefined) {
                return;
              }
              var value = largest.center;
              // NOTE: We use negative distance here
              var distance = -_this28.shortestDistance(input, value);
              var scaled = distance / _this28.modulo; // TODO: Should this actually use modulo or the current limits?
              return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, distance)], ["scaled_distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, scaled)], ["is_earlier", new Feature_1.Feature(Feature_1.Feature.Type.boolean, scaled > 0)], ["is_later", new Feature_1.Feature(Feature_1.Feature.Type.boolean, scaled < 0)]]);
            }],
            /**
             * Nearest histogram bin to input.
             * - Description: Center of the nearest bin to the input value.
             * - Derived: Count of the nearest bin to the input value.
             */
            ["nearest", function () {
              var nearest = _this28.nearestBin(input);
              if (nearest === undefined) {
                return;
              }
              return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, nearest.center)], ["count", new Feature_1.Feature(Feature_1.Feature.Type.int, nearest.count)], ["proportion", new Feature_1.Feature(Feature_1.Feature.Type.double, nearest.count / _this28.itemCount)]]);
            }],
            /**
             * Input consistency score (aka resultant vector length of distribution).
             * - Description:
             *   The length of the mean resultant vector is a crucial quantity for the measurement of circular spread or
             *   hypothesis testing in directional statistics. The closer it is to one, the more concentrated the data sample
             *   is around the mean direction.
             * - Derived: Categorical representation of the consistency score.
             * - Reference:
             *   Berens, P. (2009). CircStat: A MATLAB Toolbox for Circular Statistics. Journal of Statistical Software,
             *   31(10), 1 - 21. doi:http://dx.doi.org/10.18637/jss.v031.i10
             */
            ["consistency", function () {
              // TODO: Some tests to find out if a mean resultant length of less than 0.8 warrants being 'variable'?
              var value = _this28.resultantLength();
              if (value === undefined) {
                return;
              }
              return new Map([["score", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["is_singular", new Feature_1.Feature(Feature_1.Feature.Type.boolean, value > 1 - 1e-6)], ["is_consistent", new Feature_1.Feature(Feature_1.Feature.Type.boolean, value >= 0.8)], ["is_variable", new Feature_1.Feature(Feature_1.Feature.Type.boolean, value < 0.8)]]);
            }],
            /**
             * Input normality score.
             * - Description:
             *   Current density signed by directional distance to largest (in terms of counts) bin. An alternative
             *   specification might use directional distance to the mean. A score of how common this date/time is and if
             *   it's later or earlier than _normal). e.g., -0.1 is very abnormal and earlier than expected.
             * - Derived: Categorical representation of the normality score.
             */
            ["normality", function () {
              // TODO: Some tests to find out if a density less than 0.2 is small enough to warrant being 'abnormal'?
              var largest = _this28.largestBin();
              if (largest === undefined) {
                return;
              }
              var distance = _this28.shortestDistance(input, largest.center);
              var value = _this28.density(input) * (distance < 0 ? -1 : +1);
              return new Map([["score", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["is_earlier", new Feature_1.Feature(Feature_1.Feature.Type.boolean, distance < 0 && value < 0.2)], ["is_later", new Feature_1.Feature(Feature_1.Feature.Type.boolean, distance > 0 && value < 0.2)]]);
            }],
            /**
             * Current window
             * - Description: Breaks the histogram into 7 or 8 equi-width bins/windows. e.g., 3 hour windows or 1 day bins.
             * - Derived: Categorical representation of the consistency score.
             */
            ["seven_windows", function () {
              var width = _this28.modulo / 7;
              var bins = [].concat(_toConsumableArray(Array(7))).map(function (a, i) {
                return i * width + width;
              });
              var value = void 0;
              var start = 0;
              var counts = [];
              var _iteratorNormalCompletion58 = true;
              var _didIteratorError58 = false;
              var _iteratorError58 = undefined;

              try {
                for (var _iterator58 = bins[Symbol.iterator](), _step58; !(_iteratorNormalCompletion58 = (_step58 = _iterator58.next()).done); _iteratorNormalCompletion58 = true) {
                  var end = _step58.value;

                  var proportion = _this28.countItems(start, end) / _this28.itemCount;
                  if (input > start && input <= end) {
                    value = proportion;
                  }
                  counts.push(proportion);
                  start = end;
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

              if (value === undefined) {
                return;
              }
              return new Map([["current", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["proportions", new Feature_1.Feature(Feature_1.Feature.Type.double, counts)]]);
            }],
            /**
             * Current window
             * - Description: Breaks the histogram into 7 or 8 equi-width bins/windows. e.g., 3 hour windows or 1 day bins.
             * - Derived: Categorical representation of the consistency score.
             * TODO: Having two of these features doesn't seem ideal. Better way to capture conditional features?
             */
            ["eight_windows", function () {
              var width = _this28.modulo / 8;
              var bins = [].concat(_toConsumableArray(Array(8))).map(function (a, i) {
                return i * width + width;
              });
              var value = void 0;
              var start = 0;
              var counts = [];
              var _iteratorNormalCompletion59 = true;
              var _didIteratorError59 = false;
              var _iteratorError59 = undefined;

              try {
                for (var _iterator59 = bins[Symbol.iterator](), _step59; !(_iteratorNormalCompletion59 = (_step59 = _iterator59.next()).done); _iteratorNormalCompletion59 = true) {
                  var end = _step59.value;

                  var proportion = _this28.countItems(start, end) / _this28.itemCount;
                  if (input > start && input <= end) {
                    value = proportion;
                  }
                  counts.push(proportion);
                  start = end;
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

              if (value === undefined) {
                return;
              }
              return new Map([["current", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["proportions", new Feature_1.Feature(Feature_1.Feature.Type.double, counts)]]);
            }]]);
          }
        }]);

        return CircularHistogram;
      }(textile_crochet_1.CircularHistogram);

      exports.CircularHistogram = CircularHistogram;
      mixins_1.applyMixins(CircularHistogram, [HistogramManager_1.HistogramMixins, Feature_1.Feature.Publisher]);
      (function (CircularHistogram) {
        var Config = function () {
          function Config(maxBins, modulo, addOrCreateOn, generateOn) {
            _classCallCheck(this, Config);

            this.maxBins = maxBins;
            this.modulo = modulo;
            this.addOrCreateOn = addOrCreateOn;
            this.generateOn = generateOn;
          }

          _createClass(Config, [{
            key: "create",
            value: function create() {
              return new CircularHistogram(this.maxBins, this.modulo);
            }
          }, {
            key: "getValue",
            value: function getValue(input) {
              if (!input.timestamp) {
                return;
              }
              var datetime = luxon_1.DateTime.fromISO(input.timestamp);
              var start = void 0;
              var unit = void 0;
              switch (this.modulo) {
                case textile_crochet_1.CircularHistogram.Unit.secondsOfDay:
                  start = "day";
                  unit = "seconds";
                  break;
                case textile_crochet_1.CircularHistogram.Unit.daysOfWeek:
                  start = "week";
                  unit = "days";
                  break;
              }
              if (!start || !unit) {
                return;
              }
              return {
                value: datetime.diff(datetime.startOf(start)).as(unit),
                metadata: new Map([["offset", datetime.offset]])
              };
            }
          }]);

          return Config;
        }();

        CircularHistogram.Config = Config;
      })(CircularHistogram = exports.CircularHistogram || (exports.CircularHistogram = {}));
    }, { "../Feature": 77, "../mixins": 94, "./Managers/HistogramManager": 88, "luxon": 22, "textile-crochet": 25 }], 85: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var textile_crochet_1 = require("textile-crochet");
      var HistogramManager_1 = require("./Managers/HistogramManager");
      var Feature_1 = require("../Feature");
      var mixins_1 = require("../mixins");
      var luxon_1 = require("luxon");

      var LinearHistogram = function (_textile_crochet_1$Li) {
        _inherits(LinearHistogram, _textile_crochet_1$Li);

        function LinearHistogram(maxBins) {
          var bins = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : [];

          _classCallCheck(this, LinearHistogram);

          return _possibleConstructorReturn(this, (LinearHistogram.__proto__ || Object.getPrototypeOf(LinearHistogram)).call(this, maxBins, bins));
        }

        _createClass(LinearHistogram, [{
          key: "generate",
          value: function generate(key, association, input) {
            this.publish(key, this.generators(key, association, input));
          }
        }, {
          key: "generators",
          value: function generators(key, association, input) {
            var _this30 = this;

            return new Map([
            /**
             * Raw counts
             * - Description:
             *   Nothing fancy here, just a simple pass-through feature that returns raw counts.
             * - Derived
             *   Proportion of counts that have occurred in the current bin
             */
            ["count", function () {
              var value = _this30.itemCount;
              if (value < 1) {
                return;
              }
              var nearest = _this30.nearestBin(input);
              var proportion = nearest ? nearest.count / value : 0.0;
              return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["proportional", new Feature_1.Feature(Feature_1.Feature.Type.double, proportion)]]);
            }],
            /**
             * Raw distance to mean.
             * - Description:
             *   Mean bin center in the histogram
             * - Derived:
             *   distance between current bin and mean bin (in units of histogram)
             */
            ["mean", function () {
              var value = _this30.mean();
              if (value === undefined) {
                return;
              }
              var distance = value - input;
              var max = _this30.max();
              var min = _this30.min();
              if (max === undefined || min === undefined) {
                return;
              }
              var scaled = distance / (max - min);
              var dailyFrequency = Math.abs(value - 86400) < Math.abs(value - 86400 * 7);
              var weeklyFrequency = Math.abs(value - 86400 * 7) < Math.abs(value - 86400 * 30);
              return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, distance)], ["scaled_distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, scaled)], ["less_than", new Feature_1.Feature(Feature_1.Feature.Type.int, scaled > 0 ? 1 : 0)], ["more_than", new Feature_1.Feature(Feature_1.Feature.Type.int, scaled < 0 ? 1 : 0)], ["is_daily_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, dailyFrequency ? 1 : 0)], ["is_weekly_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, weeklyFrequency ? 1 : 0)], ["is_monthly_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, dailyFrequency === false && weeklyFrequency === false ? 1 : 0)]]);
            }],
            /**
             * Raw distance to mode.
             * - Description:
             *   The center of the largest bin in the histogram
             * - Derived:
             *   Distance (+ or -) in histogram units between input and the largest bin center.
             * ScaledDistance is the distance divided by the total spread of the histogram
             */
            ["mode", function () {
              var largest = _this30.largestBin();
              if (largest === undefined) {
                return;
              }
              var value = largest.center;
              var distance = value - input;
              var max = _this30.max();
              var min = _this30.min();
              if (max === undefined || min === undefined) {
                return;
              }
              var scaled = distance / (max - min);
              var dailyFrequency = Math.abs(value - 86400) < Math.abs(value - 86400 * 7);
              var weeklyFrequency = Math.abs(value - 86400 * 7) < Math.abs(value - 86400 * 30);
              return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, distance)], ["scaled_distance_to", new Feature_1.Feature(Feature_1.Feature.Type.double, scaled)], ["less_than", new Feature_1.Feature(Feature_1.Feature.Type.int, scaled > 0 ? 1 : 0)], ["more_than", new Feature_1.Feature(Feature_1.Feature.Type.int, scaled < 0 ? 1 : 0)], ["is_daily_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, dailyFrequency ? 1 : 0)], ["is_weekly_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, weeklyFrequency ? 1 : 0)], ["is_monthly_frequency", new Feature_1.Feature(Feature_1.Feature.Type.int, dailyFrequency === false && weeklyFrequency === false ? 1 : 0)]]);
            }],
            /**
             * Nearest histogram bin to input.
             * - Description: Center of the nearest bin to the input value.
             * - Derived: Count of the nearest bin to the input value.
             */
            ["nearest", function () {
              var nearest = _this30.nearestBin(input);
              if (nearest === undefined) {
                return;
              }
              return new Map([["value", new Feature_1.Feature(Feature_1.Feature.Type.double, nearest.center)], ["count", new Feature_1.Feature(Feature_1.Feature.Type.int, nearest.count)], ["proportion", new Feature_1.Feature(Feature_1.Feature.Type.double, nearest.count / _this30.itemCount)]]);
            }],
            /**
             * One minus the cummulative density
             */
            ["normality", function () {
              // TODO: Some tests to find out if a density less than 0.2 is small enough to warrant being 'abnormal'?
              var largest = _this30.largestBin();
              if (largest === undefined) {
                return;
              }
              var distance = largest.center - input;
              var value = _this30.density(input) * (distance < 0 ? -1 : +1);
              return new Map([["score", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["is_shorter", new Feature_1.Feature(Feature_1.Feature.Type.int, distance > 0 && value < 0.2 ? 1 : 0)], ["is_longer", new Feature_1.Feature(Feature_1.Feature.Type.int, distance < 0 && value < 0.2 ? 1 : 0)]]);
            }]]);
          }
        }]);

        return LinearHistogram;
      }(textile_crochet_1.LinearHistogram);

      exports.LinearHistogram = LinearHistogram;
      mixins_1.applyMixins(LinearHistogram, [HistogramManager_1.HistogramMixins, Feature_1.Feature.Publisher]);
      (function (LinearHistogram) {
        var Config = function () {
          function Config(maxBins, addOrCreateOn, generateOn) {
            _classCallCheck(this, Config);

            this.maxBins = maxBins;
            this.addOrCreateOn = addOrCreateOn;
            this.generateOn = generateOn;
          }

          _createClass(Config, [{
            key: "create",
            value: function create() {
              return new LinearHistogram(this.maxBins);
            }
          }, {
            key: "getValue",
            value: function getValue(input) {
              if (input.duration !== undefined) {
                return {
                  value: input.duration / 1000,
                  metadata: new Map()
                };
              }
              return;
            }
          }]);

          return Config;
        }();

        LinearHistogram.Config = Config;

        var FrequencyConfig = function (_Config) {
          _inherits(FrequencyConfig, _Config);

          function FrequencyConfig() {
            _classCallCheck(this, FrequencyConfig);

            return _possibleConstructorReturn(this, (FrequencyConfig.__proto__ || Object.getPrototypeOf(FrequencyConfig)).apply(this, arguments));
          }

          _createClass(FrequencyConfig, [{
            key: "getValue",
            value: function getValue(input, updated) {
              if (input.timestamp !== undefined && updated) {
                var between = luxon_1.DateTime.fromISO(input.timestamp).diff(luxon_1.DateTime.fromISO(updated)).as("seconds");
                return {
                  value: between,
                  metadata: new Map()
                };
              }
              return;
            }
          }]);

          return FrequencyConfig;
        }(Config);

        LinearHistogram.FrequencyConfig = FrequencyConfig;
      })(LinearHistogram = exports.LinearHistogram || (exports.LinearHistogram = {}));
    }, { "../Feature": 77, "../mixins": 94, "./Managers/HistogramManager": 88, "luxon": 22, "textile-crochet": 25 }], 86: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var HistogramManager_1 = require("./HistogramManager");
      var textile_crochet_1 = require("textile-crochet");
      var CircularHistogram_1 = require("../CircularHistogram");
      var Config = CircularHistogram_1.CircularHistogram.Config;

      var CircularHistograms = function (_HistogramManager_1$H) {
        _inherits(CircularHistograms, _HistogramManager_1$H);

        _createClass(CircularHistograms, null, [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json || Object.keys(json).length === 0) {
              return new CircularHistograms(new Map());
            }
            var outerMap = new Map();
            var _iteratorNormalCompletion60 = true;
            var _didIteratorError60 = false;
            var _iteratorError60 = undefined;

            try {
              for (var _iterator60 = Object.keys(json)[Symbol.iterator](), _step60; !(_iteratorNormalCompletion60 = (_step60 = _iterator60.next()).done); _iteratorNormalCompletion60 = true) {
                var histogramTypeKey = _step60.value;

                var histogramType = json[histogramTypeKey];
                var innerMap = new Map();
                var _iteratorNormalCompletion61 = true;
                var _didIteratorError61 = false;
                var _iteratorError61 = undefined;

                try {
                  for (var _iterator61 = Object.keys(histogramType)[Symbol.iterator](), _step61; !(_iteratorNormalCompletion61 = (_step61 = _iterator61.next()).done); _iteratorNormalCompletion61 = true) {
                    var histogramId = _step61.value;

                    var histogramWrapper = histogramType[histogramId];
                    var instance = histogramWrapper.instance;
                    if (instance !== undefined) {
                      var bins = instance.bins.data.map(function (json) {
                        var bin = new CircularHistogram_1.CircularHistogram.Bin(json.center, json.count);
                        bin.sum = json.sum;
                        return bin;
                      });
                      var histogram = new CircularHistogram_1.CircularHistogram(instance.maxBins, instance.modulo, bins);
                      histogram.isWeighted = instance.isWeighted;
                      histogram.isAdaptive = instance.isAdaptive;
                      histogram.itemCount = instance.itemCount;
                      histogram.limits = instance.limits;
                      histogram.updated = instance.updated;
                      var metadata = histogramWrapper.metadata;
                      var metadataMap = new Map();
                      var _iteratorNormalCompletion62 = true;
                      var _didIteratorError62 = false;
                      var _iteratorError62 = undefined;

                      try {
                        for (var _iterator62 = Object.keys(metadata)[Symbol.iterator](), _step62; !(_iteratorNormalCompletion62 = (_step62 = _iterator62.next()).done); _iteratorNormalCompletion62 = true) {
                          var key = _step62.value;

                          metadataMap.set(key, metadata[key]);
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

                      var instanceWrapper = {
                        instance: histogram,
                        metadata: metadataMap
                      };
                      innerMap.set(histogramId, instanceWrapper);
                    }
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

                if (innerMap.size > 0) {
                  outerMap.set(histogramTypeKey, innerMap);
                }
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

            return new CircularHistograms(outerMap);
          }
        }]);

        function CircularHistograms(histograms) {
          _classCallCheck(this, CircularHistograms);

          var configs = new Map([["arrivals_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.placesStart, [HistogramManager_1.Topic.placesTouch])], ["arrivals_dow", new Config(100, textile_crochet_1.CircularHistogram.Unit.daysOfWeek, HistogramManager_1.Topic.placesStart, [HistogramManager_1.Topic.placesTouch])], ["dwelling_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.placesTouch, [])], ["dwelling_dow", new Config(100, textile_crochet_1.CircularHistogram.Unit.daysOfWeek, HistogramManager_1.Topic.placesTouch, [])], ["departures_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.placesEnd, [HistogramManager_1.Topic.tripsTouch])], ["departures_dow", new Config(100, textile_crochet_1.CircularHistogram.Unit.daysOfWeek, HistogramManager_1.Topic.placesEnd, [HistogramManager_1.Topic.tripsTouch])], ["event_arrivals_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.eventsStart, [])], ["event_arrivals_dow", new Config(100, textile_crochet_1.CircularHistogram.Unit.daysOfWeek, HistogramManager_1.Topic.eventsStart, [])], ["states_sod", new Config(100, textile_crochet_1.CircularHistogram.Unit.secondsOfDay, HistogramManager_1.Topic.statesTouch, [])]]);
          return _possibleConstructorReturn(this, (CircularHistograms.__proto__ || Object.getPrototypeOf(CircularHistograms)).call(this, histograms, configs));
        }

        _createClass(CircularHistograms, [{
          key: "generators",
          value: function generators(key, association, input) {
            // TODO: Are there any manager-level features needed for circular histogram?
            return new Map();
          }
        }]);

        return CircularHistograms;
      }(HistogramManager_1.HistogramManager);

      exports.CircularHistograms = CircularHistograms;
    }, { "../CircularHistogram": 84, "./HistogramManager": 88, "textile-crochet": 25 }], 87: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var rug = require("textile-rug");
      var textile_cycles_1 = require("textile-cycles");
      var Feature_1 = require("../../Feature");
      var mixins_1 = require("../../mixins");
      var HistogramManager_1 = require("./HistogramManager");

      var CyclesManager = function (_textile_cycles_1$Cyc) {
        _inherits(CyclesManager, _textile_cycles_1$Cyc);

        _createClass(CyclesManager, null, [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json || !json.cycles) {
              return new CyclesManager([], json.working);
            }
            try {
              return new CyclesManager(json.cycles, json.working);
            } catch (error) {
              rug.log(error.toString(), "Error parsing CyclesManager");
              return new CyclesManager([]);
            }
          }
        }]);

        function CyclesManager(cycles, working) {
          _classCallCheck(this, CyclesManager);

          // Subscribe to external merges and removals
          var _this33 = _possibleConstructorReturn(this, (CyclesManager.__proto__ || Object.getPrototypeOf(CyclesManager)).call(this, cycles, working));

          pubsub.subscribe(HistogramManager_1.Topic.placesMerge, function (topic, data) {
            _this33.merge(data.updated, data.removed);
          });
          pubsub.subscribe(HistogramManager_1.Topic.placesRemove, function (topic, data) {
            _this33.remove(data);
          });
          // Subscribe to gps trip summaries
          // TODO: Are we concerned with wifi trips?
          pubsub.subscribe(HistogramManager_1.Topic.tripsSummary, function (topic, data) {
            var summary = data;
            _this33.add(summary.from, summary.to, summary.start, summary.end);
            // Generate features
            _this33.generate("cycles", summary.to, 0);
          });
          // Subscribe to place touches
          pubsub.subscribe(HistogramManager_1.Topic.placesTouch, function (topic, data) {
            _this33.generate("cycles", data.association, data.duration);
          });
          // Subscribe to trip touches
          pubsub.subscribe(HistogramManager_1.Topic.tripsTouch, function (topic, data) {
            _this33.generate("cycles", data.association, -1);
          });
          // Subscribe to home model output
          pubsub.subscribe("features.models.is.home", function (topic, data) {
            if (data.type === Feature_1.Feature.Type.double && data.value > 0.95 && data.association) {
              _this33.setInitialAssociation(data.association);
            }
          });
          return _this33;
        }

        _createClass(CyclesManager, [{
          key: "generate",
          value: function generate(key, association, input) {
            this.publish(key, this.generators(key, association, input));
          }
        }, {
          key: "add",
          value: function add(from, to, fromEnd, toStart) {
            _get(CyclesManager.prototype.__proto__ || Object.getPrototypeOf(CyclesManager.prototype), "add", this).call(this, from, to, fromEnd, toStart);
          }
        }, {
          key: "generators",
          value: function generators(key, association, input) {
            var _this34 = this;

            return new Map([["stops_left", function () {
              var connects = [].concat.apply([], _get(CyclesManager.prototype.__proto__ || Object.getPrototypeOf(CyclesManager.prototype), "getCurrentCycles", _this34).call(_this34).map(function (cycle) {
                return cycle.stopsLeft(association);
              })).filter(function (c) {
                return c !== undefined;
              });
              if (connects.length === 0) {
                return;
              }
              var sum = connects.length > 0 ? connects.reduce(function (a, b) {
                return a + b;
              }) : 0;
              var value = Math.round(sum / connects.length);
              return new Map([["mean", new Feature_1.Feature(Feature_1.Feature.Type.double, value)]]);
            }], ["time_left", function () {
              var connects = [].concat.apply([], _get(CyclesManager.prototype.__proto__ || Object.getPrototypeOf(CyclesManager.prototype), "getCurrentCycles", _this34).call(_this34).map(function (cycle) {
                return cycle.timeAfter(association);
              })).filter(function (c) {
                return c !== undefined;
              });
              if (connects.length === 0) {
                return;
              }
              var sum = connects.length > 0 ? connects.reduce(function (a, b) {
                return a + b;
              }) : 0;
              var avg = sum / connects.length;
              var remaining = input ? avg - input : avg;
              var value = remaining > 0 ? remaining : 0.0;
              return new Map([["mean", new Feature_1.Feature(Feature_1.Feature.Type.double, value)]]);
            }]]);
          }
        }]);

        return CyclesManager;
      }(textile_cycles_1.Cycles.Manager);

      exports.CyclesManager = CyclesManager;
      mixins_1.applyMixins(CyclesManager, [Feature_1.Feature.Publisher]);
    }, { "../../Feature": 77, "../../mixins": 94, "./HistogramManager": 88, "pubsub-js": 24, "textile-cycles": 30, "textile-rug": 57 }], 88: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var Feature_1 = require("../../Feature");
      var mixins_1 = require("../../mixins");
      var luxon_1 = require("luxon");
      var Topic;
      (function (Topic) {
        Topic["placesStart"] = "places.gps.start";
        Topic["placesTouch"] = "places.gps.touch";
        Topic["placesEnd"] = "places.gps.end";
        Topic["placesSummary"] = "places.gps.summary";
        Topic["placesMerge"] = "places.merge";
        Topic["placesRemove"] = "places.remove";
        Topic["tripsStart"] = "trips.gps.start";
        Topic["tripsTouch"] = "trips.gps.touch";
        Topic["tripsEnd"] = "trips.gps.end";
        Topic["tripsSummary"] = "trips.gps.summary";
        Topic["transitionsMerge"] = "transitions.merge";
        Topic["transitionsRemove"] = "transitions.remove";
        Topic["statesStart"] = "states.start";
        Topic["statesTouch"] = "states.touch";
        Topic["statesEnd"] = "states.end";
        Topic["eventsStart"] = "events.start";
        Topic["eventsEnd"] = "events.end";
      })(Topic = exports.Topic || (exports.Topic = {}));

      var HistogramManager = function () {
        function HistogramManager(histograms, configs) {
          var _this35 = this;

          _classCallCheck(this, HistogramManager);

          this.histograms = histograms;
          this.configs = configs;
          // Subscribe to the topics of interest

          var _loop4 = function _loop4(key, config) {
            pubsub.subscribe(config.addOrCreateOn, function (topic, data) {
              _this35.add(key, data, config);
            });
            var _iteratorNormalCompletion68 = true;
            var _didIteratorError68 = false;
            var _iteratorError68 = undefined;

            try {
              for (var _iterator68 = config.generateOn[Symbol.iterator](), _step68; !(_iteratorNormalCompletion68 = (_step68 = _iterator68.next()).done); _iteratorNormalCompletion68 = true) {
                var topic = _step68.value;

                pubsub.subscribe(topic, function (topic, data) {
                  var value = config.getValue(data);
                  if (!value) {
                    return;
                  }
                  var keySet = _this35.histograms.get(key);
                  if (!keySet) {
                    return;
                  }
                  var histogram = keySet.get(data.association);
                  if (!histogram) {
                    return;
                  }
                  histogram.instance.generate(key, data.association, value.value);
                  _this35.generate(key, data.association, value.value);
                });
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
          };

          var _iteratorNormalCompletion63 = true;
          var _didIteratorError63 = false;
          var _iteratorError63 = undefined;

          try {
            for (var _iterator63 = this.configs[Symbol.iterator](), _step63; !(_iteratorNormalCompletion63 = (_step63 = _iterator63.next()).done); _iteratorNormalCompletion63 = true) {
              var _ref51 = _step63.value;

              var _ref52 = _slicedToArray(_ref51, 2);

              var key = _ref52[0];
              var config = _ref52[1];

              _loop4(key, config);
            }
            // Subscribe to external merges and removals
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

          pubsub.subscribe(Topic.placesMerge, function (topic, data) {
            var _iteratorNormalCompletion64 = true;
            var _didIteratorError64 = false;
            var _iteratorError64 = undefined;

            try {
              for (var _iterator64 = _this35.histograms.keys()[Symbol.iterator](), _step64; !(_iteratorNormalCompletion64 = (_step64 = _iterator64.next()).done); _iteratorNormalCompletion64 = true) {
                var key = _step64.value;

                _this35.merge(key, data.updated, data.removed);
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
          pubsub.subscribe(Topic.placesRemove, function (topic, data) {
            var _iteratorNormalCompletion65 = true;
            var _didIteratorError65 = false;
            var _iteratorError65 = undefined;

            try {
              for (var _iterator65 = _this35.histograms.keys()[Symbol.iterator](), _step65; !(_iteratorNormalCompletion65 = (_step65 = _iterator65.next()).done); _iteratorNormalCompletion65 = true) {
                var key = _step65.value;

                _this35.remove(key, data);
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
          });
          pubsub.subscribe(Topic.transitionsMerge, function (topic, data) {
            var _iteratorNormalCompletion66 = true;
            var _didIteratorError66 = false;
            var _iteratorError66 = undefined;

            try {
              for (var _iterator66 = _this35.histograms.keys()[Symbol.iterator](), _step66; !(_iteratorNormalCompletion66 = (_step66 = _iterator66.next()).done); _iteratorNormalCompletion66 = true) {
                var key = _step66.value;

                _this35.merge(key, data.updated, data.removed);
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
          });
          pubsub.subscribe(Topic.transitionsRemove, function (topic, data) {
            var _iteratorNormalCompletion67 = true;
            var _didIteratorError67 = false;
            var _iteratorError67 = undefined;

            try {
              for (var _iterator67 = _this35.histograms.keys()[Symbol.iterator](), _step67; !(_iteratorNormalCompletion67 = (_step67 = _iterator67.next()).done); _iteratorNormalCompletion67 = true) {
                var key = _step67.value;

                _this35.remove(key, data);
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
          });
        }

        _createClass(HistogramManager, [{
          key: "generate",
          value: function generate(key, association, input) {
            this.publish(key, this.generators(key, association, input));
          }
        }, {
          key: "generators",
          value: function generators(key, association, input) {
            return new Map();
          }
        }, {
          key: "add",
          value: function add(key, input, config) {
            if (!this.histograms.has(key)) {
              this.histograms.set(key, new Map());
            }
            var keySet = this.histograms.get(key);
            var histogram = keySet.get(input.association);
            var value = config.getValue(input, histogram ? histogram.instance.updated : undefined);
            if (!histogram) {
              histogram = {
                instance: config.create(),
                metadata: value ? value.metadata : new Map()
              };
              keySet.set(input.association, histogram);
            } else if (value) {
              var _iteratorNormalCompletion69 = true;
              var _didIteratorError69 = false;
              var _iteratorError69 = undefined;

              try {
                for (var _iterator69 = value.metadata[Symbol.iterator](), _step69; !(_iteratorNormalCompletion69 = (_step69 = _iterator69.next()).done); _iteratorNormalCompletion69 = true) {
                  var _ref53 = _step69.value;

                  var _ref54 = _slicedToArray(_ref53, 2);

                  var _key10 = _ref54[0];
                  var val = _ref54[1];

                  histogram.metadata.set(_key10, val);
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
            }
            histogram.instance.updated = input.timestamp;
            if (value) {
              histogram.instance.push(value.value, 1);
              // Generate features
              histogram.instance.generate(key, input.association, value.value);
              this.generate(key, input.association, value.value);
            }
          }
        }, {
          key: "merge",
          value: function merge(key, parent, child) {
            var keySet = this.histograms.get(key);
            if (!keySet) {
              return;
            }
            var childH = keySet.get(child);
            var parentH = keySet.get(parent);
            if (!childH) {
              return;
            }
            if (parentH) {
              var pDate = parentH.instance.updated;
              var cDate = childH.instance.updated ? childH.instance.updated : pDate;
              var mostRecent = cDate ? pDate ? cDate > pDate ? cDate : pDate : cDate : undefined;
              parentH.instance = parentH.instance.merge(childH.instance);
              parentH.instance.updated = mostRecent;
              this.remove(key, child);
            } else {
              this.rename(key, parent, child);
            }
          }
        }, {
          key: "remove",
          value: function remove(key, association) {
            var keySet = this.histograms.get(key);
            if (keySet) {
              keySet.delete(association);
            }
          }
        }, {
          key: "rename",
          value: function rename(key, parent, child) {
            var keySet = this.histograms.get(key);
            if (!keySet) {
              return;
            }
            var childH = keySet.get(child);
            if (childH) {
              keySet.set(parent, childH);
              this.remove(key, child);
            }
          }
        }, {
          key: "serialize",
          value: function serialize() {
            var obj = {};
            var _iteratorNormalCompletion70 = true;
            var _didIteratorError70 = false;
            var _iteratorError70 = undefined;

            try {
              for (var _iterator70 = this.histograms[Symbol.iterator](), _step70; !(_iteratorNormalCompletion70 = (_step70 = _iterator70.next()).done); _iteratorNormalCompletion70 = true) {
                var _ref55 = _step70.value;

                var _ref56 = _slicedToArray(_ref55, 2);

                var key = _ref56[0];
                var histograms = _ref56[1];

                obj[key] = {};
                var _iteratorNormalCompletion71 = true;
                var _didIteratorError71 = false;
                var _iteratorError71 = undefined;

                try {
                  for (var _iterator71 = histograms[Symbol.iterator](), _step71; !(_iteratorNormalCompletion71 = (_step71 = _iterator71.next()).done); _iteratorNormalCompletion71 = true) {
                    var _ref57 = _step71.value;

                    var _ref58 = _slicedToArray(_ref57, 2);

                    var association = _ref58[0];
                    var hist = _ref58[1];

                    var metadata = {};
                    var _iteratorNormalCompletion72 = true;
                    var _didIteratorError72 = false;
                    var _iteratorError72 = undefined;

                    try {
                      for (var _iterator72 = hist.metadata[Symbol.iterator](), _step72; !(_iteratorNormalCompletion72 = (_step72 = _iterator72.next()).done); _iteratorNormalCompletion72 = true) {
                        var _ref59 = _step72.value;

                        var _ref60 = _slicedToArray(_ref59, 2);

                        var _key11 = _ref60[0];
                        var val = _ref60[1];

                        metadata[_key11] = val;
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

                    obj[key][association] = {
                      instance: hist.instance,
                      metadata: metadata
                    };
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

            return obj;
          }
        }]);

        return HistogramManager;
      }();

      exports.HistogramManager = HistogramManager;
      mixins_1.applyMixins(HistogramManager, [Feature_1.Feature.Publisher]);

      var HistogramMixins = function () {
        function HistogramMixins() {
          _classCallCheck(this, HistogramMixins);
        }

        _createClass(HistogramMixins, [{
          key: "decay",
          value: function decay() {
            var halfLife = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 360;

            // A sigmoid function decay from 0->360 days, 15% decay by 360 days of inactivity
            // https://imgur.com/a/cF7lV
            if (this.updated) {
              var daysOld = luxon_1.DateTime.local().diff(luxon_1.DateTime.fromISO(this.updated)).as("days");
              var xShift = 12 * (daysOld / (2 * halfLife));
              return daysOld > halfLife ? 0.5 : 1 - 1 / (1 + Math.exp(-(xShift - 6)));
            }
            return 1;
          }
        }]);

        return HistogramMixins;
      }();

      exports.HistogramMixins = HistogramMixins;
    }, { "../../Feature": 77, "../../mixins": 94, "luxon": 22, "pubsub-js": 24 }], 89: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var HistogramManager_1 = require("./HistogramManager");
      var LinearHistogram_1 = require("../LinearHistogram");
      var Feature_1 = require("../../Feature");
      var Config = LinearHistogram_1.LinearHistogram.Config;
      var FrequencyConfig = LinearHistogram_1.LinearHistogram.FrequencyConfig;

      var LinearHistograms = function (_HistogramManager_1$H2) {
        _inherits(LinearHistograms, _HistogramManager_1$H2);

        _createClass(LinearHistograms, null, [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json || Object.keys(json).length === 0) {
              return new LinearHistograms(new Map());
            }
            var outerMap = new Map();
            var _iteratorNormalCompletion73 = true;
            var _didIteratorError73 = false;
            var _iteratorError73 = undefined;

            try {
              for (var _iterator73 = Object.keys(json)[Symbol.iterator](), _step73; !(_iteratorNormalCompletion73 = (_step73 = _iterator73.next()).done); _iteratorNormalCompletion73 = true) {
                var histogramTypeKey = _step73.value;

                var histogramType = json[histogramTypeKey];
                var innerMap = new Map();
                var _iteratorNormalCompletion74 = true;
                var _didIteratorError74 = false;
                var _iteratorError74 = undefined;

                try {
                  for (var _iterator74 = Object.keys(histogramType)[Symbol.iterator](), _step74; !(_iteratorNormalCompletion74 = (_step74 = _iterator74.next()).done); _iteratorNormalCompletion74 = true) {
                    var histogramId = _step74.value;

                    var histogramWrapper = histogramType[histogramId];
                    var instance = histogramWrapper.instance;
                    if (instance !== undefined) {
                      var bins = instance.bins.data.map(function (json) {
                        var bin = new LinearHistogram_1.LinearHistogram.Bin(json.center, json.count);
                        bin.sum = json.sum;
                        bin.spread = json.spread;
                        return bin;
                      });
                      var histogram = new LinearHistogram_1.LinearHistogram(instance.maxBins, bins);
                      histogram.isWeighted = instance.isWeighted;
                      histogram.isAdaptive = instance.isAdaptive;
                      histogram.itemCount = instance.itemCount;
                      histogram.limits = instance.limits;
                      histogram.updated = instance.updated;
                      var metadata = histogramWrapper.metadata;
                      var metadataMap = new Map();
                      var _iteratorNormalCompletion75 = true;
                      var _didIteratorError75 = false;
                      var _iteratorError75 = undefined;

                      try {
                        for (var _iterator75 = Object.keys(metadata)[Symbol.iterator](), _step75; !(_iteratorNormalCompletion75 = (_step75 = _iterator75.next()).done); _iteratorNormalCompletion75 = true) {
                          var key = _step75.value;

                          metadataMap.set(key, metadata[key]);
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

                      var instanceWrapper = {
                        instance: histogram,
                        metadata: metadataMap
                      };
                      innerMap.set(histogramId, instanceWrapper);
                    }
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

                if (innerMap.size > 0) {
                  outerMap.set(histogramTypeKey, innerMap);
                }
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

            return new LinearHistograms(outerMap);
          }
        }]);

        function LinearHistograms(histograms) {
          _classCallCheck(this, LinearHistograms);

          var configs = new Map([["dwelling_durations", new Config(100, HistogramManager_1.Topic.placesEnd, [HistogramManager_1.Topic.placesTouch])], ["trip_durations", new Config(100, HistogramManager_1.Topic.tripsEnd, [HistogramManager_1.Topic.tripsTouch])], ["state_durations", new Config(100, HistogramManager_1.Topic.statesEnd, [HistogramManager_1.Topic.statesTouch])], ["visit_frequencies", new FrequencyConfig(100, HistogramManager_1.Topic.placesStart, [])], ["event_frequencies", new FrequencyConfig(100, HistogramManager_1.Topic.eventsStart, [])]]);
          return _possibleConstructorReturn(this, (LinearHistograms.__proto__ || Object.getPrototypeOf(LinearHistograms)).call(this, histograms, configs));
        }

        _createClass(LinearHistograms, [{
          key: "generators",
          value: function generators(key, association, input) {
            var _this37 = this;

            // Here you have access to all the linear hists, so could return something like rank dwell_durations
            // by looking at the key for dwell_durations
            return new Map([
            /**
             * Calculates the index of the current ordered sum (x axis) relative to all other ordered sums
             */
            ["ordered_sum", function () {
              var keySet = _this37.histograms.get(key);
              if (!keySet) {
                return;
              }
              var sums = [];
              var currentTotal = 0;
              var currentWithDecay = 0;
              var _iteratorNormalCompletion76 = true;
              var _didIteratorError76 = false;
              var _iteratorError76 = undefined;

              try {
                for (var _iterator76 = keySet[Symbol.iterator](), _step76; !(_iteratorNormalCompletion76 = (_step76 = _iterator76.next()).done); _iteratorNormalCompletion76 = true) {
                  var _ref61 = _step76.value;

                  var _ref62 = _slicedToArray(_ref61, 2);

                  var assoc = _ref62[0];
                  var histogram = _ref62[1];

                  var currentValue = histogram.instance.bins.reduce(function (a, b) {
                    return a + b.sum;
                  }, 0);
                  var decay = currentValue * histogram.instance.decay(180);
                  sums.push([currentValue, decay]);
                  if (assoc === association) {
                    currentTotal = currentValue;
                    currentWithDecay = decay;
                  }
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

              var value = sums.sort(function (a, b) {
                return a[0] - b[0];
              }).findIndex(function (el) {
                return el[0] === currentTotal;
              });
              var normalized = (value < 20 ? 20 - value : 0) / 20.0;
              var decayedValue = sums.sort(function (a, b) {
                return a[1] - b[1];
              }).findIndex(function (el) {
                return el[1] === currentWithDecay;
              });
              var normalizedDecay = (decayedValue < 20 ? 20 - decayedValue : 0) / 20.0;
              return new Map([["index", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["normalized", new Feature_1.Feature(Feature_1.Feature.Type.double, normalized)], ["decayed", new Feature_1.Feature(Feature_1.Feature.Type.double, decayedValue)], ["normalizedDecay", new Feature_1.Feature(Feature_1.Feature.Type.double, normalizedDecay)]]);
            }]]);
          }
        }]);

        return LinearHistograms;
      }(HistogramManager_1.HistogramManager);

      exports.LinearHistograms = LinearHistograms;
    }, { "../../Feature": 77, "../LinearHistogram": 85, "./HistogramManager": 88 }], 90: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var rug = require("textile-rug");
      var textile_tags_1 = require("textile-tags");
      var Feature_1 = require("../../Feature");
      var mixins_1 = require("../../mixins");
      var HistogramManager_1 = require("./HistogramManager");

      var TagsManager = function (_textile_tags_1$Tags$) {
        _inherits(TagsManager, _textile_tags_1$Tags$);

        _createClass(TagsManager, null, [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json || !json.tags) {
              return new TagsManager([]);
            }
            try {
              return new TagsManager(json.tags);
            } catch (error) {
              rug.log(error.toString(), "Error parsing TagsManager");
              return new TagsManager([]);
            }
          }
        }]);

        function TagsManager(tags) {
          _classCallCheck(this, TagsManager);

          // Subscribe to external merges and removals
          var _this38 = _possibleConstructorReturn(this, (TagsManager.__proto__ || Object.getPrototypeOf(TagsManager)).call(this, tags));

          pubsub.subscribe(HistogramManager_1.Topic.placesMerge, function (topic, data) {
            _this38.merge(data.updated, data.removed);
          });
          pubsub.subscribe(HistogramManager_1.Topic.placesRemove, function (topic, data) {
            _this38.remove(data);
          });
          // Subscribe to home model output
          pubsub.subscribe("features.models.is.home", function (topic, data) {
            if (data.type === Feature_1.Feature.Type.double && data.association) {
              if (data.value > 0.95) {
                _this38.add(data.association, data.created, true, "home");
              }
              _this38.generate("tags", data.association, "place");
            }
          });
          // Subscribe to place touches
          pubsub.subscribe(HistogramManager_1.Topic.placesTouch, function (topic, data) {
            _this38.generate("tags", data.association, "place");
          });
          // Subscribe to trip touches
          pubsub.subscribe(HistogramManager_1.Topic.tripsTouch, function (topic, data) {
            _this38.generate("tags", data.association, "trip");
          });
          return _this38;
        }

        _createClass(TagsManager, [{
          key: "generate",
          value: function generate(key, association, input) {
            this.publish(key, this.generators(key, association, input));
          }
        }, {
          key: "add",
          value: function add(association, created, unique, text, associatedValue, description, rank) {
            _get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "add", this).call(this, association, created, unique, text);
            // Generate features
            this.generate("tags", association, "place");
          }
        }, {
          key: "generators",
          value: function generators(key, association, input) {
            var _this39 = this;

            return new Map([["at", function () {
              if (input === "place") {
                var homeTag = _get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "exists", _this39).call(_this39, "home");
                if (homeTag) {
                  var value = _get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "exists", _this39).call(_this39, "home", association) ? 1 : 0;
                  return new Map([["home", new Feature_1.Feature(Feature_1.Feature.Type.int, value)]]);
                }
              }
              return;
            }], ["departed", function () {
              if (input === "trip") {
                var homeTag = _get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "exists", _this39).call(_this39, "home");
                if (homeTag) {
                  var value = _get(TagsManager.prototype.__proto__ || Object.getPrototypeOf(TagsManager.prototype), "exists", _this39).call(_this39, "home", association) ? 1 : 0;
                  return new Map([["home", new Feature_1.Feature(Feature_1.Feature.Type.int, value)]]);
                }
              }
              return;
            }]]);
          }
        }]);

        return TagsManager;
      }(textile_tags_1.Tags.Manager);

      exports.TagsManager = TagsManager;
      mixins_1.applyMixins(TagsManager, [Feature_1.Feature.Publisher]);
    }, { "../../Feature": 77, "../../mixins": 94, "./HistogramManager": 88, "pubsub-js": 24, "textile-rug": 57, "textile-tags": 59 }], 91: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var rug = require("textile-rug");
      var textile_transitions_1 = require("textile-transitions");
      var Feature_1 = require("../../Feature");
      var mixins_1 = require("../../mixins");
      var HistogramManager_1 = require("./HistogramManager");

      var TransitionsManager = function (_textile_transitions_) {
        _inherits(TransitionsManager, _textile_transitions_);

        _createClass(TransitionsManager, null, [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json || !json.transitions) {
              return new TransitionsManager([]);
            }
            try {
              return new TransitionsManager(json.transitions);
            } catch (error) {
              rug.log(error.toString(), "Error parsing Transitions.Manager");
              return new TransitionsManager([]);
            }
          }
        }]);

        function TransitionsManager(transitions) {
          _classCallCheck(this, TransitionsManager);

          // Subscribe to external merges and removals
          var _this40 = _possibleConstructorReturn(this, (TransitionsManager.__proto__ || Object.getPrototypeOf(TransitionsManager)).call(this, transitions));

          pubsub.subscribe(HistogramManager_1.Topic.placesMerge, function (topic, data) {
            _this40.merge(data.updated, data.removed);
          });
          pubsub.subscribe(HistogramManager_1.Topic.placesRemove, function (topic, data) {
            _this40.remove(data);
          });
          // Subscribe to gps trip summaries
          // TODO: Are we concered with wifi trips?
          pubsub.subscribe(HistogramManager_1.Topic.tripsSummary, function (topic, data) {
            var summary = data;
            var value = summary.fromDwell ? summary.fromDwell.duration / 1000 : 0;
            var between = summary.duration / 1000;
            _this40.add(summary.from, summary.to, value, between, summary.end);
          });
          // Subscribe to place touches
          pubsub.subscribe(HistogramManager_1.Topic.placesTouch, function (topic, data) {
            _this40.generate("transitions", data.association, data.duration);
          });
          // Subscribe to trip touches
          pubsub.subscribe(HistogramManager_1.Topic.tripsTouch, function (topic, data) {
            _this40.generate("transitions", data.association, data.duration);
          });
          return _this40;
        }

        _createClass(TransitionsManager, [{
          key: "generate",
          value: function generate(key, association, input) {
            this.publish(key, this.generators(key, association, input));
          }
        }, {
          key: "add",
          value: function add(from, to, value, between, created) {
            _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "add", this).call(this, from, to, value, between, created);
            // Generate features
            this.generate("transitions", to, value);
          }
        }, {
          key: "generators",
          value: function generators(key, association, input) {
            var _this41 = this;

            // We may want to tweak this, but for now:
            // - if association is a full transition id, then a new transition was added
            // - otherwise, id will be the place we're at OR the origin place of a current trip
            return new Map([["inbound", function () {
              var value = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "rankInboundPercentileForPlaceId", _this41).call(_this41, association);
              var normalized = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "rankInboundPercentileForPlaceId", _this41).call(_this41, association, 20);
              if (value === undefined || normalized === undefined) {
                return;
              }
              return new Map([["rank", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["normalized", new Feature_1.Feature(Feature_1.Feature.Type.double, normalized)]]);
            }], ["outbound", function () {
              var value = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "rankOutboundPercentileForPlaceId", _this41).call(_this41, association);
              var normalized = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "rankOutboundPercentileForPlaceId", _this41).call(_this41, association, 20);
              if (value === undefined || normalized === undefined) {
                return;
              }
              return new Map([["rank", new Feature_1.Feature(Feature_1.Feature.Type.double, value)], ["normalized", new Feature_1.Feature(Feature_1.Feature.Type.double, normalized)]]);
            }], ["centrality", function () {
              var value = _get(TransitionsManager.prototype.__proto__ || Object.getPrototypeOf(TransitionsManager.prototype), "centralityMetrics", _this41).call(_this41).get(association);
              if (value === undefined) {
                return;
              }
              return new Map([["degree", new Feature_1.Feature(Feature_1.Feature.Type.double, value.degree || 0)], ["eigenvector", new Feature_1.Feature(Feature_1.Feature.Type.double, value.eigenvector || 0)]]);
            }]]);
          }
        }]);

        return TransitionsManager;
      }(textile_transitions_1.Transitions.Manager);

      exports.TransitionsManager = TransitionsManager;
      mixins_1.applyMixins(TransitionsManager, [Feature_1.Feature.Publisher]);
    }, { "../../Feature": 77, "../../mixins": 94, "./HistogramManager": 88, "pubsub-js": 24, "textile-rug": 57, "textile-transitions": 61 }], 92: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var pubsub = require("pubsub-js");
      var rug = require("textile-rug");
      var Feature_1 = require("./Feature");
      var mixins_1 = require("./mixins");
      var HistogramManager_1 = require("./Sketches/Managers/HistogramManager");
      var luxon_1 = require("luxon");

      var StateManager = function () {
        _createClass(StateManager, null, [{
          key: "fromJSON",
          value: function fromJSON(json) {
            if (!json || !json.states || Object.keys(json.states).length === 0) {
              return new StateManager();
            }
            try {
              var states = new Map();
              var _iteratorNormalCompletion77 = true;
              var _didIteratorError77 = false;
              var _iteratorError77 = undefined;

              try {
                for (var _iterator77 = Object.keys(json.states)[Symbol.iterator](), _step77; !(_iteratorNormalCompletion77 = (_step77 = _iterator77.next()).done); _iteratorNormalCompletion77 = true) {
                  var key = _step77.value;

                  var state = json.states[key];
                  if (state.started && state.duration !== undefined && state.active !== undefined) {
                    states.set(key, state);
                  }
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

              return new StateManager(states);
            } catch (error) {
              rug.log(error.toString(), "Error parsing StateManager");
              return new StateManager();
            }
          }
        }]);

        function StateManager(states) {
          _classCallCheck(this, StateManager);

          this.states = states || new Map();
        }
        /**
         * Add or Update a state. Emits start, ongoing, and end events.
         * @param {string} name
         * @param {boolean} active
         * @param {string} timestamp
         */


        _createClass(StateManager, [{
          key: "update",
          value: function update(name, active, timestamp) {
            var state = this.states.get(name);
            if (!state) {
              state = {
                started: timestamp,
                duration: 0,
                active: false
              };
              this.states.set(name, state);
            }
            if (active) {
              if (!state.active) {
                // The state has started
                state.started = timestamp;
                var _data2 = {
                  association: name,
                  timestamp: state.started
                };
                pubsub.publishSync(HistogramManager_1.Topic.statesStart, _data2);
              }
              state.active = true;
              // This is an ongoing state
              state.duration = luxon_1.DateTime.fromISO(timestamp).diff(luxon_1.DateTime.fromISO(state.started)).as("seconds");
              var data = {
                association: name,
                timestamp: timestamp,
                duration: state.duration
              };
              pubsub.publishSync(HistogramManager_1.Topic.statesTouch, data);
            } else if (state.active) {
              // The state has ended
              state.active = false;
              var _data3 = {
                association: name,
                timestamp: timestamp,
                duration: state.duration
              };
              pubsub.publishSync(HistogramManager_1.Topic.statesEnd, _data3);
            }
          }
        }, {
          key: "generate",
          value: function generate(key) {
            this.publish(key, this.generators(key));
          }
        }, {
          key: "generators",
          value: function generators(key) {
            var entries = new Map();

            var _loop5 = function _loop5(name, state) {
              /**
               * Reports whether or not the state is active and the current duration (of active states)
               */
              entries.set(name, function () {
                var baseMap = new Map([["is_active", new Feature_1.Feature(Feature_1.Feature.Type.boolean, state.active)]]);
                if (state.active) {
                  baseMap.set("duration", new Feature_1.Feature(Feature_1.Feature.Type.double, state.duration));
                }
                return baseMap;
              });
            };

            var _iteratorNormalCompletion78 = true;
            var _didIteratorError78 = false;
            var _iteratorError78 = undefined;

            try {
              for (var _iterator78 = this.states[Symbol.iterator](), _step78; !(_iteratorNormalCompletion78 = (_step78 = _iterator78.next()).done); _iteratorNormalCompletion78 = true) {
                var _ref63 = _step78.value;

                var _ref64 = _slicedToArray(_ref63, 2);

                var name = _ref64[0];
                var state = _ref64[1];

                _loop5(name, state);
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

            return entries;
          }
        }, {
          key: "serialize",
          value: function serialize() {
            var obj = { states: {} };
            var _iteratorNormalCompletion79 = true;
            var _didIteratorError79 = false;
            var _iteratorError79 = undefined;

            try {
              for (var _iterator79 = this.states[Symbol.iterator](), _step79; !(_iteratorNormalCompletion79 = (_step79 = _iterator79.next()).done); _iteratorNormalCompletion79 = true) {
                var _ref65 = _step79.value;

                var _ref66 = _slicedToArray(_ref65, 2);

                var name = _ref66[0];
                var state = _ref66[1];

                obj.states[name] = state;
              }
            } catch (err) {
              _didIteratorError79 = true;
              _iteratorError79 = err;
            } finally {
              try {
                if (!_iteratorNormalCompletion79 && _iterator79.return) {
                  _iterator79.return();
                }
              } finally {
                if (_didIteratorError79) {
                  throw _iteratorError79;
                }
              }
            }

            return obj;
          }
        }]);

        return StateManager;
      }();

      exports.StateManager = StateManager;
      mixins_1.applyMixins(StateManager, [Feature_1.Feature.Publisher]);
    }, { "./Feature": 77, "./Sketches/Managers/HistogramManager": 88, "./mixins": 94, "luxon": 22, "pubsub-js": 24, "textile-rug": 57 }], 93: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var textile_needlepoint_1 = require("textile-needlepoint");
      var luxon_1 = require("luxon");
      var UIApplicationState;
      (function (UIApplicationState) {
        UIApplicationState["active"] = "active";
        UIApplicationState["inactive"] = "inactive";
        UIApplicationState["background"] = "background";
      })(UIApplicationState = exports.UIApplicationState || (exports.UIApplicationState = {}));
      var UIBatteryState;
      (function (UIBatteryState) {
        UIBatteryState["unknown"] = "unknown";
        UIBatteryState["unplugged"] = "unplugged";
        UIBatteryState["charging"] = "charging";
        UIBatteryState["full"] = "full";
      })(UIBatteryState = exports.UIBatteryState || (exports.UIBatteryState = {}));
      var TickType;
      (function (TickType) {
        TickType["silentPush"] = "silentPush";
        TickType["gpsVisit"] = "gpsVisit";
        TickType["gpsRoute"] = "gpsRoute";
        TickType["customEvent"] = "customEvent";
      })(TickType = exports.TickType || (exports.TickType = {}));
      function getISODate(timestamp) {
        if (typeof timestamp === "string") {
          return timestamp;
        }
        if (!isNaN(timestamp)) {
          return luxon_1.DateTime.fromMillis(timestamp).toISO();
        }
        return;
      }
      function getTickFrom(json) {
        if (!json || !json.id || !json.timestamp || !json.data) {
          return;
        }
        var type = void 0;
        switch (json.data.type) {
          case "silent_push":
            type = TickType.silentPush;
            break;
          case "gps_visit":
            type = TickType.gpsVisit;
            break;
          case "gps_route":
            type = TickType.gpsRoute;
            break;
          case "custom_event":
            type = TickType.customEvent;
            break;
          default:
            return;
        }
        var uiApplicationState = void 0;
        switch (json.data.application_state.value) {
          case 0:
            uiApplicationState = UIApplicationState.active;
            break;
          case 1:
            uiApplicationState = UIApplicationState.inactive;
            break;
          case 2:
            uiApplicationState = UIApplicationState.background;
            break;
          default:
            return;
        }
        var applicationStateTs = getISODate(json.data.application_state.timestamp);
        if (!applicationStateTs) {
          return;
        }
        var applicationState = {
          timestamp: applicationStateTs,
          state: uiApplicationState
        };
        var uiBatteryState = void 0;
        switch (json.data.battery_state.value1) {
          case 0:
            uiBatteryState = UIBatteryState.unknown;
            break;
          case 1:
            uiBatteryState = UIBatteryState.unplugged;
            break;
          case 2:
            uiBatteryState = UIBatteryState.charging;
            break;
          case 3:
            uiBatteryState = UIBatteryState.full;
            break;
          default:
            return;
        }
        var batteryStateTs = getISODate(json.data.battery_state.timestamp);
        if (!batteryStateTs) {
          return;
        }
        var batteryState = {
          timestamp: batteryStateTs,
          state: uiBatteryState,
          value: json.data.battery_state.value2
        };
        var tickTs = getISODate(json.timestamp_iso) || getISODate(json.timestamp);
        if (!tickTs) {
          return;
        }
        var tick = {
          id: json.id,
          timestamp: tickTs,
          sdkVersion: json.sdk_version,
          type: type,
          applicationState: applicationState,
          batteryState: batteryState
        };
        if (json.data.wifi_record) {
          var wifiRecordTs = getISODate(json.data.wifi_record.timestamp);
          if (!wifiRecordTs) {
            return;
          }
          tick.wifiRecord = {
            timestamp: wifiRecordTs,
            bssid: json.data.wifi_record.bssid,
            ssid: json.data.wifi_record.ssid
          };
        }
        if (json.data.activity_records) {
          tick.activityRecords = [];
          var _iteratorNormalCompletion80 = true;
          var _didIteratorError80 = false;
          var _iteratorError80 = undefined;

          try {
            for (var _iterator80 = json.data.activity_records[Symbol.iterator](), _step80; !(_iteratorNormalCompletion80 = (_step80 = _iterator80.next()).done); _iteratorNormalCompletion80 = true) {
              var record = _step80.value;

              var recordTs = getISODate(record.timestamp);
              if (!recordTs) {
                continue;
              }
              record.timestamp = recordTs;
              var entry = record.value && record.value.length !== undefined ? textile_needlepoint_1.Motion.ActivityRecord.fromCompactJSON(record) : textile_needlepoint_1.Motion.ActivityRecord.fromJSON(record);
              if (entry) {
                tick.activityRecords.push(entry);
              }
            }
          } catch (err) {
            _didIteratorError80 = true;
            _iteratorError80 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion80 && _iterator80.return) {
                _iterator80.return();
              }
            } finally {
              if (_didIteratorError80) {
                throw _iteratorError80;
              }
            }
          }
        }
        var data = json.data.data;
        switch (tick.type) {
          case TickType.gpsVisit:
            if (!data || !data.action || !data.coordinate || !data.horizontal_accuracy) {
              return;
            }
            var action = void 0;
            var _type = data.action.type;
            var primaryTs = getISODate(data.action.primary_timestamp);
            var secondaryTs = getISODate(data.action.secondary_timestamp);
            if (!primaryTs) {
              return;
            }
            switch (_type) {
              case "arrive":
                action = {
                  type: textile_needlepoint_1.VisitAction.Type.arrive,
                  arrivalTime: primaryTs
                };
                break;
              case "depart":
                if (!secondaryTs) {
                  return;
                }
                action = {
                  type: textile_needlepoint_1.VisitAction.Type.depart,
                  arrivalTime: secondaryTs,
                  departureTime: primaryTs
                };
                break;
              default:
                return;
            }
            tick.gpsVisit = {
              action: action,
              location: {
                timestamp: primaryTs,
                latitude: data.coordinate[1],
                longitude: data.coordinate[0],
                horizontalAccuracy: data.horizontal_accuracy
              }
            };
            break;
          case TickType.gpsRoute:
            if (!data || !data.location || !data.timestamp) {
              return;
            }
            var locationTs = getISODate(data.location.timestamp);
            if (!locationTs) {
              return;
            }
            var location = {
              timestamp: data.location.timestamp,
              latitude: data.location.coordinate[1],
              longitude: data.location.coordinate[0],
              horizontalAccuracy: data.location.horizontal_accuracy,
              verticalAccuracy: data.location.vertical_accuracy,
              altitude: data.location.altitude,
              course: data.location.course,
              speed: data.location.speed,
              floor: data.location.floor
            };
            var gpsRouteTs = getISODate(data.timestamp);
            if (!gpsRouteTs) {
              return;
            }
            tick.gpsRoute = {
              timestamp: gpsRouteTs,
              location: location
            };
            break;
          case TickType.customEvent:
            if (!data || !data.name || !data.timestamp) {
              return;
            }
            var customEventTs = getISODate(data.timestamp);
            if (!customEventTs) {
              return;
            }
            tick.customEvent = {
              timestamp: customEventTs,
              name: data.name
            };
            break;
          default:
            break;
        }
        return tick;
      }
      exports.getTickFrom = getTickFrom;
    }, { "luxon": 22, "textile-needlepoint": 33 }], 94: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      function applyMixins(derivedCtor, baseCtors) {
        baseCtors.forEach(function (baseCtor) {
          Object.getOwnPropertyNames(baseCtor.prototype).forEach(function (name) {
            derivedCtor.prototype[name] = baseCtor.prototype[name];
          });
        });
      }
      exports.applyMixins = applyMixins;
    }, {}], 95: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var rug = require("textile-rug");
      function _save(loom) {
        var pretty = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : false;

        var state = void 0;
        try {
          state = JSON.stringify({
            gpsManager: loom.gpsManager,
            wifiManager: loom.wifiManager,
            wifiVisits: loom.wifiVisits,
            stateManager: loom.stateManager.serialize(),
            places: loom.places,
            transitions: loom.transitions,
            circularHistograms: loom.circularHistograms.serialize(),
            linearHistograms: loom.linearHistograms.serialize()
          }, undefined, pretty ? 4 : 0);
        } catch (error) {
          rug.log(error);
        }
        if (!state) {
          return;
        }
        if (typeof __save === "function") {
          __save(state);
        }
        return state;
      }
      exports.default = _save;
    }, { "textile-rug": 57 }], 96: [function (require, module, exports) {
      "use strict";

      Object.defineProperty(exports, "__esModule", { value: true });
      var rug = require("textile-rug");
      function _stream(features) {
        var payload = void 0;
        try {
          payload = JSON.stringify(features);
        } catch (error) {
          rug.log(error);
        }
        if (!payload) {
          return;
        }
        if (typeof __stream === "function") {
          __stream(payload);
        } else {
          var keys = [];
          var _iteratorNormalCompletion81 = true;
          var _didIteratorError81 = false;
          var _iteratorError81 = undefined;

          try {
            for (var _iterator81 = features.keys()[Symbol.iterator](), _step81; !(_iteratorNormalCompletion81 = (_step81 = _iterator81.next()).done); _iteratorNormalCompletion81 = true) {
              var key = _step81.value;

              keys.push(key);
            }
          } catch (err) {
            _didIteratorError81 = true;
            _iteratorError81 = err;
          } finally {
            try {
              if (!_iteratorNormalCompletion81 && _iterator81.return) {
                _iterator81.return();
              }
            } finally {
              if (_didIteratorError81) {
                throw _iteratorError81;
              }
            }
          }

          rug.log(keys.length > 0 ? keys.join(",") : "empty", "Mock stream");
        }
      }
      exports.default = _stream;
    }, { "textile-rug": 57 }] }, {}, [1])(1);
});
