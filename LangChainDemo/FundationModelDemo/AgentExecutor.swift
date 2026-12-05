//
//  AgentExecutor.swift
//  FundationModelDemo
//
//  Created by bsorrentino on 14/03/24.
//

import Foundation
import LangGraph

typealias AgentAction = String
typealias AgentFinish = String
typealias BaseMessage = String

enum AgentOutcome /* Union */ {
    case action(AgentAction)
    case finish(AgentFinish)
}


struct AgentExecutorState : AgentState {
    
    static var schema: Channels = {
        [
            "intermediate_steps": AppenderChannel<(AgentAction, String)>(),
            "chat_history": AppenderChannel<BaseMessage>(),
        ]
    }()

    var data: [String : Any]
        
    init(_ initState: [String : Any]) {
        data = initState
    }
       
    // from langchain
    var input:String? {
        value("input")
    }

    var chatHistory:[BaseMessage]? {
        value("chat_history" )
    }
    
    var agentOutcome:AgentOutcome? {
        return value("agent_outcome")
    }
    
    var intermediate_steps: [(AgentAction, String)]? {
        value("intermediate_steps" )
    }
    
    // Tracing
    var start:Double? {
        value("start")
    }
    var cost:Double? {
        value("cost")
    }
}


public func runAgent( input: String ) async throws -> Void {
    
    let workflow = StateGraph( channels: AgentExecutorState.schema ) {
        AgentExecutorState( $0 )
    }
    
    try workflow.addNode( "call_start" ) { state in

        ["start": Date.now.timeIntervalSince1970]
    }
    
    try workflow.addNode( "call_end" ) { state in
         
        var cost:Double = 0

        if let start = state.start {
            cost = Date.now.timeIntervalSince1970 - start
            
        }
        
        return [ "cost": cost ]
    }

    try workflow.addNode("call_agent" ) { state in
        
        guard state.input != nil else {
            throw CompiledGraphError.executionError("'input' argument not found in state!")
        }
        guard state.intermediate_steps != nil else {
            throw CompiledGraphError.executionError("'intermediate_steps' property not found in state!")
        }

        return [:]
    }

    try workflow.addNode("call_action" ) { state in
        
        guard let agentOutcome = state.agentOutcome else {
            throw CompiledGraphError.executionError("'agent_outcome' property not found in state!")
        }

        guard case .action(_) = agentOutcome else {
            throw CompiledGraphError.executionError("'agent_outcome' is not an action!")
        }

        
        return [:]
    }

    try workflow.addEdge(sourceId: START, targetId: "call_start")
    try workflow.addEdge(sourceId: "call_end", targetId: END)
    
    try workflow.addEdge(sourceId: "call_start", targetId: "call_agent")
    try workflow.addEdge(sourceId: "call_action", targetId: "call_agent")
    try workflow.addConditionalEdge( sourceId: "call_agent", condition: { state in
        
        guard let agentOutcome = state.agentOutcome else {
            throw CompiledGraphError.executionError("'agent_outcome' property not found in state!")
        }

        return switch agentOutcome {
            case .finish:
                "finish"
            case .action:
                "continue"
            }

    }, edgeMapping: [
        "continue" : "call_action",
        "finish": "call_end"])
    
    
    let runner = try workflow.compile()
    
    let input = "test"
    
    for try await result in runner.stream( .args([ "input": input, "chat_history": [] ])) {
        print( "-------------")
        print( "Agent Output of \(result.node)" )
        print( result.state )
    }
    print( "-------------")

}
