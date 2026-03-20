extends Node3D

var rd:RenderingDevice = RenderingServer.get_rendering_device()
var pipeline

var vertex_buffer
var vertex_array
var indirect_buffer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var vertices:PackedFloat32Array = PackedFloat32Array([
		-1.0, 0.0, 0.0,
		0.0, 1.0, 0.0,
		1.0, 0.0, 0.0
	])
	
	
	var attr := RDVertexAttribute.new()
	attr.location = 0
	attr.format = RenderingDevice.DATA_FORMAT_R32G32B32_SFLOAT
	attr.offset = 0
	attr.stride = 12

	var vertex_format = rd.vertex_format_create([attr])
	
	vertex_buffer = rd.vertex_buffer_create(vertices.size()*4, vertices.to_byte_array())
	vertex_array = rd.vertex_array_create(3, vertex_format, [vertex_buffer])
	
	var indirect_data: = PackedInt32Array([
		3, #vertex count,
		1, #instance count,
		0, #first vertex,
		0 #offset
	])
	
	indirect_buffer = rd.storage_buffer_create(indirect_data.size()*4, indirect_data.to_byte_array(), RenderingDevice.STORAGE_BUFFER_USAGE_DISPATCH_INDIRECT)
	
	var render_shader_file = load("res://Work in Progress/Indirect Draw/indirect_test.glsl")
	var render_shader_spirv = render_shader_file.get_spirv()
	var render_shader = rd.shader_create_from_spirv(render_shader_spirv)
	
	#var framebuffer_attachments:= RDAttachmentFormat.new()
	#framebuffer_attachments.format = RenderingDevice.DATA_FORMAT_R32G32B32A32_SFLOAT
	
	#var framebuffer_format = rd.framebuffer_format_create([framebuffer_attachments]);
	var framebuffer_format = rd.screen_get_framebuffer_format()
	
	#Code from github:
	var pipeline_rasterization_state := RDPipelineRasterizationState.new()
	pipeline_rasterization_state.cull_mode = RenderingDevice.POLYGON_CULL_DISABLED
	var pipeline_multisample_state := RDPipelineMultisampleState.new()
	var pipeline_depthstencil_state := RDPipelineDepthStencilState.new()
	var pipeline_colorblend_state := RDPipelineColorBlendState.new()
	var pipeline_colorblend_state_attachment := RDPipelineColorBlendStateAttachment.new()
	pipeline_colorblend_state.attachments.append(pipeline_colorblend_state_attachment)
	
	var pipeline_colorblend_state_transparent := RDPipelineColorBlendState.new()
	var pipeline_colorblend_state_attachment_transparent := RDPipelineColorBlendStateAttachment.new()
	pipeline_colorblend_state_attachment_transparent.alpha_blend_op = RenderingDevice.BLEND_OP_ADD
	pipeline_colorblend_state_attachment_transparent.color_blend_op = RenderingDevice.BLEND_OP_ADD
	pipeline_colorblend_state_attachment_transparent.src_color_blend_factor = RenderingDevice.BLEND_FACTOR_SRC_ALPHA
	pipeline_colorblend_state_attachment_transparent.dst_color_blend_factor = RenderingDevice.BLEND_FACTOR_ONE_MINUS_SRC_ALPHA
	pipeline_colorblend_state_attachment_transparent.src_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
	pipeline_colorblend_state_attachment_transparent.dst_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ONE_MINUS_SRC_ALPHA
	pipeline_colorblend_state_attachment_transparent.enable_blend = false
	pipeline_colorblend_state_transparent.attachments.append(pipeline_colorblend_state_attachment_transparent)
	
	#Code from github end
	
	pipeline = rd.render_pipeline_create(render_shader,
		framebuffer_format,
		vertex_format,
		RenderingDevice.RENDER_PRIMITIVE_TRIANGLES,
		pipeline_rasterization_state,
		pipeline_multisample_state,
		pipeline_depthstencil_state,
		pipeline_colorblend_state_transparent)
	
	uniform_set = rd.uniform_set_create([], render_shader, 0)
	return
var uniform_set 

func _process(_delta:float) -> void:
	#if Input.is_action_pressed("enter"):
	dispatch()
	
	
	return

func dispatch() -> void:
	var drawlist = rd.draw_list_begin_for_screen()
	
	rd.draw_list_bind_vertex_array(drawlist, vertex_array)
	rd.draw_list_bind_uniform_set(drawlist, uniform_set, 0)
	rd.draw_list_bind_render_pipeline(drawlist, pipeline)
	
	rd.draw_list_draw_indirect(
		drawlist,
		false,
		indirect_buffer,
		0,
		1,
		16
	)
	
	rd.draw_list_end()
	return
